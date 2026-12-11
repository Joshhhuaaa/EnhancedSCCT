#include "stdafx.h"
#include "common.hpp"
#include "feature.hpp"
#include "pt_device.hpp"
#include "pt_runtime_files.hpp"

#include <atomic>
#include <span>
#include <thread>
#include <winhttp.h>
#include <bcrypt.h>

// AMD's files are fetched as they are in the FidelityFX SDK's repository at its release tag. NVIDIA's are in the
// Streamline SDK's release zip only (276 MB), so just the six entries are read out of it with range requests (about
// 54 MB) and inflated here. Every DLL is checked against the SHA-256 of the SDK version the reconstructor is built
// for (FidelityFX SDK 2.4.0, Streamline 2.14.16) before it replaces anything; the SDKs' licence texts come along.
// A restart starts a second copy of the game with ENHANCEDSCCT_WAIT_PID set: it waits for this one to end before the
// engine starts (the engine allows one copy at a time).

namespace
{
    struct File
    {
        const wchar_t* name;      // in System\plugins
        const char*    source;    // AMD: path in the repository; NVIDIA: entry in the zip
        uint32_t       size;
        const char*    sha256;    // empty: a licence text, not checked
    };

    constexpr const wchar_t* AmdRaw =
        L"https://raw.githubusercontent.com/GPUOpen-LibrariesAndSDKs/FidelityFX-SDK/v2.4.0/";
    constexpr File AmdFiles[] = {
        { L"amd_fidelityfx_loader_dx12.dll", "Kits/FidelityFX/signedbin/amd_fidelityfx_loader_dx12.dll", 39184,
          "e2191d3c0828be45eb8affd4e3ec0378f2293adc345b772a7170edcf3b021ecb" },
        { L"amd_fidelityfx_denoiser_dx12.dll", "Kits/FidelityFX/signedbin/amd_fidelityfx_denoiser_dx12.dll", 8993552,
          "4ca5182d5c8a855441e0c82673716e4776f9afcfadfdb4225d2fc6113b0f853c" },
        { L"amd_fidelityfx_upscaler_dx12.dll", "Kits/FidelityFX/signedbin/amd_fidelityfx_upscaler_dx12.dll", 57664272,
          "aad4fccccb29084a655f9a4f9f613bd22c8c03fb4a0f8840148cc6543b4ccace" },
        { L"amd_fidelityfx_license.md", "Kits/FidelityFX/docs/license.md", 0, "" },
    };

    constexpr const wchar_t* NvidiaZip =
        L"https://github.com/NVIDIA-RTX/Streamline/releases/download/v2.14.16/streamline-sdk-v2.14.16.zip";
    constexpr File NvidiaFiles[] = {
        { L"sl.interposer.dll", "bin/x64/sl.interposer.dll", 652928,
          "b1d7395aebd7b9722841d64dcf7433680020b6a8e421f851c16d5ba0c2182edf" },
        { L"sl.common.dll", "bin/x64/sl.common.dll", 843904,
          "38eea3b4209afc455636ea372b5933d65fcc13becec6c84d101dcfc4d8648f75" },
        { L"sl.dlss.dll", "bin/x64/sl.dlss.dll", 422016,
          "18871eea87c90345da97d8109faa81ea7d5840e8d99b51b55b0e46cfa177f84e" },
        { L"sl.dlss_d.dll", "bin/x64/sl.dlss_d.dll", 437376,
          "8dff36fd063094eb1f659e8d4dcd52c7423859a9c4a3df3796084c48412d60ac" },
        { L"nvngx_dlss.dll", "bin/x64/nvngx_dlss.dll", 58956912,
          "d00b5b0ab29c3ca101b70c3a5ecb3a01b7ef33766a3383a28a18623083e6123e" },
        { L"nvngx_dlssd.dll", "bin/x64/nvngx_dlssd.dll", 48343664,
          "b49435ae346f227feafe7bbe937d88277ea0ee7323975ec06488f377fdb46cee" },
        { L"streamline_license.txt", "license.txt", 0, "" },
        { L"nvngx_dlss.license.txt", "bin/x64/nvngx_dlss.license.txt", 0, "" },
    };
    constexpr uint32_t AmdMB = 64;      // what is downloaded
    constexpr uint32_t NvidiaMB = 52;   // compressed, as in the zip

    constexpr wchar_t WaitPidVariable[] = L"ENHANCEDSCCT_WAIT_PID";

    std::atomic<PtFilesState> g_state{ PtFilesState::Missing };
    std::atomic<uint64_t>     g_received{ 0 };
    std::atomic<uint64_t>     g_total{ 1 };
    std::once_flag            g_checked;

    bool Nvidia()
    {
        return pt::Device::VendorId() == 0x10DE;
    }

    std::span<const File> Files()
    {
        if (Nvidia())
            return NvidiaFiles;
        return AmdFiles;
    }

    std::filesystem::path Target(const File& file)
    {
        return sAsiPath / file.name;
    }

    bool AllPresent()
    {
        for (const auto& file : Files())
        {
            std::error_code error;
            if (!file.size)
                continue;
            if (std::filesystem::file_size(Target(file), error) != file.size || error)
                return false;
        }
        return true;
    }

    // --- SHA-256

    std::string Sha256(std::span<const uint8_t> data)
    {
        BCRYPT_ALG_HANDLE algorithm = nullptr;
        BCRYPT_HASH_HANDLE hash = nullptr;
        uint8_t digest[32]{};
        bool ok = BCRYPT_SUCCESS(BCryptOpenAlgorithmProvider(&algorithm, BCRYPT_SHA256_ALGORITHM, nullptr, 0)) &&
            BCRYPT_SUCCESS(BCryptCreateHash(algorithm, &hash, nullptr, 0, nullptr, 0, 0));
        for (size_t at = 0; ok && at < data.size(); at += 1u << 24)
            ok = BCRYPT_SUCCESS(BCryptHashData(hash, const_cast<uint8_t*>(data.data() + at),
                static_cast<ULONG>(std::min<size_t>(data.size() - at, 1u << 24)), 0));
        ok = ok && BCRYPT_SUCCESS(BCryptFinishHash(hash, digest, sizeof(digest), 0));
        if (hash)
            BCryptDestroyHash(hash);
        if (algorithm)
            BCryptCloseAlgorithmProvider(algorithm, 0);
        if (!ok)
            return {};
        std::string hex;
        for (uint8_t b : digest)
            hex += std::format("{:02x}", b);
        return hex;
    }

    // --- raw deflate (RFC 1951), after Mark Adler's puff

    class Inflater
    {
    public:
        Inflater(std::span<const uint8_t> in, std::vector<uint8_t>& out) : in_(in), out_(out) {}

        bool Run()
        {
            bool last = false;
            while (!last && !error_)
            {
                last = Bits(1) != 0;
                switch (Bits(2))
                {
                case 0: Stored(); break;
                case 1: Fixed(); break;
                case 2: Dynamic(); break;
                default: error_ = true;
                }
            }
            return !error_;
        }

    private:
        struct Huffman
        {
            uint16_t count[16]{};
            uint16_t symbol[320]{};
        };

        int Bits(int need)
        {
            uint32_t value = bitBuffer_;
            while (bitCount_ < need)
            {
                if (pos_ >= in_.size())
                {
                    error_ = true;
                    return 0;
                }
                value |= static_cast<uint32_t>(in_[pos_++]) << bitCount_;
                bitCount_ += 8;
            }
            bitBuffer_ = value >> need;
            bitCount_ -= need;
            return static_cast<int>(value & ((1u << need) - 1));
        }

        void Stored()
        {
            bitBuffer_ = 0;
            bitCount_ = 0;
            if (pos_ + 4 > in_.size())
            {
                error_ = true;
                return;
            }
            const uint32_t length = in_[pos_] | (in_[pos_ + 1] << 8);
            const uint32_t check = in_[pos_ + 2] | (in_[pos_ + 3] << 8);
            pos_ += 4;
            if (length != (~check & 0xFFFF) || pos_ + length > in_.size())
            {
                error_ = true;
                return;
            }
            out_.insert(out_.end(), in_.begin() + pos_, in_.begin() + pos_ + length);
            pos_ += length;
        }

        int Decode(const Huffman& h)
        {
            int code = 0, first = 0, index = 0;
            for (int length = 1; length < 16; ++length)
            {
                code |= Bits(1);
                if (error_)
                    return -1;
                const int count = h.count[length];
                if (code - count < first)
                    return h.symbol[index + (code - first)];
                index += count;
                first += count;
                first <<= 1;
                code <<= 1;
            }
            error_ = true;
            return -1;
        }

        static int Build(Huffman& h, const uint8_t* lengths, int n)
        {
            std::fill(std::begin(h.count), std::end(h.count), uint16_t{ 0 });
            for (int i = 0; i < n; ++i)
                h.count[lengths[i]]++;
            if (h.count[0] == n)
                return 0;
            int left = 1;
            for (int length = 1; length < 16; ++length)
            {
                left <<= 1;
                left -= h.count[length];
                if (left < 0)
                    return left;
            }
            uint16_t offsets[16]{};
            for (int length = 1; length < 15; ++length)
                offsets[length + 1] = offsets[length] + h.count[length];
            for (int i = 0; i < n; ++i)
                if (lengths[i])
                    h.symbol[offsets[lengths[i]]++] = static_cast<uint16_t>(i);
            return left;
        }

        void Codes(const Huffman& lengthCodes, const Huffman& distanceCodes)
        {
            static constexpr uint16_t LengthBase[] = { 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59,
                                                       67, 83, 99, 115, 131, 163, 195, 227, 258 };
            static constexpr uint8_t LengthExtra[] = { 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4,
                                                       5, 5, 5, 5, 0 };
            static constexpr uint16_t DistanceBase[] = { 1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193, 257, 385,
                                                         513, 769, 1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577 };
            static constexpr uint8_t DistanceExtra[] = { 0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10,
                                                         10, 11, 11, 12, 12, 13, 13 };
            for (;;)
            {
                int symbol = Decode(lengthCodes);
                if (error_ || symbol < 0)
                    return;
                if (symbol < 256)
                {
                    out_.push_back(static_cast<uint8_t>(symbol));
                    continue;
                }
                if (symbol == 256)
                    return;
                symbol -= 257;
                if (symbol >= 29)
                {
                    error_ = true;
                    return;
                }
                const size_t length = LengthBase[symbol] + Bits(LengthExtra[symbol]);
                const int distanceSymbol = Decode(distanceCodes);
                if (error_ || distanceSymbol < 0 || distanceSymbol >= 30)
                {
                    error_ = true;
                    return;
                }
                const size_t distance = DistanceBase[distanceSymbol] + Bits(DistanceExtra[distanceSymbol]);
                if (error_ || distance > out_.size())
                {
                    error_ = true;
                    return;
                }
                const size_t from = out_.size() - distance;
                for (size_t i = 0; i < length; ++i)
                    out_.push_back(out_[from + i]);
            }
        }

        void Fixed()
        {
            static const auto tables = [] {
                std::pair<Huffman, Huffman> t;
                uint8_t lengths[320];
                int i = 0;
                for (; i < 144; ++i) lengths[i] = 8;
                for (; i < 256; ++i) lengths[i] = 9;
                for (; i < 280; ++i) lengths[i] = 7;
                for (; i < 288; ++i) lengths[i] = 8;
                Build(t.first, lengths, 288);
                for (i = 0; i < 30; ++i) lengths[i] = 5;
                Build(t.second, lengths, 30);
                return t;
            }();
            Codes(tables.first, tables.second);
        }

        void Dynamic()
        {
            static constexpr uint8_t Order[19] = { 16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15 };
            const int literals = Bits(5) + 257;
            const int distances = Bits(5) + 1;
            const int codeLengths = Bits(4) + 4;
            if (error_ || literals > 286 || distances > 30)
            {
                error_ = true;
                return;
            }
            uint8_t lengths[320]{};
            for (int i = 0; i < codeLengths; ++i)
                lengths[Order[i]] = static_cast<uint8_t>(Bits(3));
            Huffman lengthCodes, distanceCodes;
            if (Build(lengthCodes, lengths, 19) != 0)
            {
                error_ = true;
                return;
            }
            std::fill(std::begin(lengths), std::end(lengths), uint8_t{ 0 });
            for (int index = 0; index < literals + distances && !error_;)
            {
                int symbol = Decode(lengthCodes);
                if (symbol < 0)
                    return;
                if (symbol < 16)
                {
                    lengths[index++] = static_cast<uint8_t>(symbol);
                    continue;
                }
                uint8_t value = 0;
                int repeat = 0;
                if (symbol == 16)
                {
                    if (index == 0)
                    {
                        error_ = true;
                        return;
                    }
                    value = lengths[index - 1];
                    repeat = 3 + Bits(2);
                }
                else if (symbol == 17)
                    repeat = 3 + Bits(3);
                else
                    repeat = 11 + Bits(7);
                if (index + repeat > literals + distances)
                {
                    error_ = true;
                    return;
                }
                while (repeat--)
                    lengths[index++] = value;
            }
            if (error_ || lengths[256] == 0)
            {
                error_ = true;
                return;
            }
            const int literalLeft = Build(lengthCodes, lengths, literals);
            const int distanceLeft = Build(distanceCodes, lengths + literals, distances);
            if ((literalLeft < 0 || (literalLeft > 0 && literals - lengthCodes.count[0] != 1)) ||
                (distanceLeft < 0 || (distanceLeft > 0 && distances - distanceCodes.count[0] != 1)))
            {
                error_ = true;
                return;
            }
            Codes(lengthCodes, distanceCodes);
        }

        std::span<const uint8_t> in_;
        std::vector<uint8_t>&    out_;
        size_t   pos_ = 0;
        uint32_t bitBuffer_ = 0;
        int      bitCount_ = 0;
        bool     error_ = false;
    };

    // --- HTTPS

    struct Handle
    {
        HINTERNET h = nullptr;
        ~Handle() { if (h) WinHttpCloseHandle(h); }
    };

    class Http
    {
    public:
        Http()
        {
            session_.h = WinHttpOpen(L"EnhancedSCCT", WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY, WINHTTP_NO_PROXY_NAME,
                WINHTTP_NO_PROXY_BYPASS, 0);
        }

        // Bytes [from, to] (to < 0: to the end) to the sink; false on any failure, which is logged.
        // `size` receives the whole resource's size.
        bool Get(const std::wstring& url, int64_t from, int64_t to, const std::function<bool(const uint8_t*, size_t)>& sink,
                 uint64_t* size = nullptr)
        {
            URL_COMPONENTS parts{ sizeof(parts) };
            wchar_t host[256]{}, path[2048]{};
            parts.lpszHostName = host;
            parts.dwHostNameLength = static_cast<DWORD>(std::size(host));
            parts.lpszUrlPath = path;
            parts.dwUrlPathLength = static_cast<DWORD>(std::size(path));
            if (!session_.h || !WinHttpCrackUrl(url.c_str(), 0, 0, &parts))
                return Fail("bad address or no session", url);

            Handle connection{ WinHttpConnect(session_.h, host, parts.nPort, 0) };
            Handle request{ connection.h ? WinHttpOpenRequest(connection.h, L"GET", path, nullptr, WINHTTP_NO_REFERER,
                WINHTTP_DEFAULT_ACCEPT_TYPES, parts.nScheme == INTERNET_SCHEME_HTTPS ? WINHTTP_FLAG_SECURE : 0) : nullptr };
            if (!request.h)
                return Fail("could not open the request", url);

            const bool ranged = from > 0 || to >= 0;
            const std::wstring range = ranged ? (to >= 0 ? std::format(L"Range: bytes={}-{}", from, to)
                                                         : std::format(L"Range: bytes={}-", from)) : L"";
            if (!WinHttpSendRequest(request.h, ranged ? range.c_str() : WINHTTP_NO_ADDITIONAL_HEADERS, ranged ? -1L : 0,
                                    WINHTTP_NO_REQUEST_DATA, 0, 0, 0) ||
                !WinHttpReceiveResponse(request.h, nullptr))
                return Fail("no response", url);

            DWORD status = 0, length = sizeof(status);
            WinHttpQueryHeaders(request.h, WINHTTP_QUERY_STATUS_CODE | WINHTTP_QUERY_FLAG_NUMBER, WINHTTP_HEADER_NAME_BY_INDEX,
                &status, &length, WINHTTP_NO_HEADER_INDEX);
            if (status != (ranged ? 206u : 200u))
                return Fail(std::format("HTTP {}", status), url);

            if (size)
            {
                wchar_t text[128]{};
                DWORD bytes = sizeof(text);
                if (ranged && WinHttpQueryHeaders(request.h, WINHTTP_QUERY_CONTENT_RANGE, WINHTTP_HEADER_NAME_BY_INDEX, text,
                                                  &bytes, WINHTTP_NO_HEADER_INDEX))
                {
                    auto slash = wcschr(text, L'/');
                    *size = slash ? _wcstoui64(slash + 1, nullptr, 10) : 0;
                }
                else
                {
                    *size = 0;
                }
            }

            std::vector<uint8_t> buffer(1 << 16);
            for (;;)
            {
                DWORD read = 0;
                if (!WinHttpReadData(request.h, buffer.data(), static_cast<DWORD>(buffer.size()), &read))
                    return Fail("connection lost", url);
                if (read == 0)
                    return true;
                if (!sink(buffer.data(), read))
                    return false;
            }
        }

    private:
        static bool Fail(const std::string& why, const std::wstring& url)
        {
            spdlog::error("PtFiles: {} ({}, error {})", why, std::filesystem::path(url).string(), GetLastError());
            return false;
        }

        Handle session_;
    };

    bool Store(const File& file, std::span<const uint8_t> data)
    {
        if (file.size && data.size() != file.size)
        {
            spdlog::error("PtFiles: {} is {} bytes, expected {}", Target(file).filename().string(), data.size(), file.size);
            return false;
        }
        if (*file.sha256)
        {
            const auto hash = Sha256(data);
            if (hash != file.sha256)
            {
                spdlog::error("PtFiles: {} has SHA-256 {}, expected {}", Target(file).filename().string(), hash, file.sha256);
                return false;
            }
        }

        auto temporary = Target(file);
        temporary += L".download";
        {
            std::ofstream out(temporary, std::ios::binary | std::ios::trunc);
            out.write(reinterpret_cast<const char*>(data.data()), static_cast<std::streamsize>(data.size()));
            if (!out)
            {
                spdlog::error("PtFiles: could not write {}", temporary.string());
                return false;
            }
        }
        if (!MoveFileExW(temporary.c_str(), Target(file).c_str(), MOVEFILE_REPLACE_EXISTING | MOVEFILE_WRITE_THROUGH))
        {
            spdlog::error("PtFiles: could not put {} in place ({})", Target(file).string(), GetLastError());
            DeleteFileW(temporary.c_str());
            return false;
        }
        spdlog::info("PtFiles: {} in place ({} bytes{})", Target(file).filename().string(), data.size(),
            *file.sha256 ? ", SHA-256 checked" : "");
        return true;
    }

    // The sink that keeps a download in memory and counts its progress
    auto Collect(std::vector<uint8_t>& data)
    {
        return [&data](const uint8_t* bytes, size_t count) {
            data.insert(data.end(), bytes, bytes + count);
            g_received += count;
            return true;
        };
    }

    bool DownloadAmd(Http& http)
    {
        uint64_t total = 0;
        for (const auto& file : AmdFiles)
            total += file.size ? file.size : 70000;
        g_total = total;

        for (const auto& file : AmdFiles)
        {
            std::vector<uint8_t> data;
            data.reserve(file.size);
            const std::wstring url = AmdRaw + std::filesystem::path(file.source).wstring();
            if (!http.Get(url, 0, -1, Collect(data)) || !Store(file, data))
                return false;
        }
        return true;
    }

    template <typename T>
    T Read(const std::vector<uint8_t>& data, size_t at)
    {
        T value{};
        if (at + sizeof(T) <= data.size())
            std::memcpy(&value, data.data() + at, sizeof(T));
        return value;
    }

    bool DownloadNvidia(Http& http)
    {
        // The zip's end record, then its central directory
        uint64_t zipSize = 0;
        std::vector<uint8_t> probe;
        if (!http.Get(NvidiaZip, 0, 0, [&](const uint8_t* b, size_t n) { probe.insert(probe.end(), b, b + n); return true; }, &zipSize) ||
            zipSize < 22)
            return false;

        std::vector<uint8_t> tail;
        const uint64_t tailFrom = zipSize > 65536 ? zipSize - 65536 : 0;
        if (!http.Get(NvidiaZip, static_cast<int64_t>(tailFrom), static_cast<int64_t>(zipSize - 1),
                      [&](const uint8_t* b, size_t n) { tail.insert(tail.end(), b, b + n); return true; }))
            return false;
        size_t end = std::string::npos;
        for (size_t i = tail.size() - 22; i + 1 > 0; --i)
            if (Read<uint32_t>(tail, i) == 0x06054B50)
            {
                end = i;
                break;
            }
        if (end == std::string::npos)
        {
            spdlog::error("PtFiles: the Streamline zip has no end record");
            return false;
        }
        const uint32_t directorySize = Read<uint32_t>(tail, end + 12);
        const uint32_t directoryAt = Read<uint32_t>(tail, end + 16);

        std::vector<uint8_t> directory;
        if (!http.Get(NvidiaZip, directoryAt, static_cast<int64_t>(directoryAt) + directorySize - 1,
                      [&](const uint8_t* b, size_t n) { directory.insert(directory.end(), b, b + n); return true; }))
            return false;

        struct Entry
        {
            const File* file;
            uint16_t method;
            uint32_t packed, size, local;
        };
        std::vector<Entry> entries;
        for (size_t at = 0; at + 46 <= directory.size() && Read<uint32_t>(directory, at) == 0x02014B50;)
        {
            const uint16_t nameLength = Read<uint16_t>(directory, at + 28);
            const uint16_t extraLength = Read<uint16_t>(directory, at + 30);
            const uint16_t commentLength = Read<uint16_t>(directory, at + 32);
            const std::string name(reinterpret_cast<const char*>(directory.data() + at + 46), nameLength);
            for (const auto& file : NvidiaFiles)
                if (name == file.source)
                    entries.push_back({ &file, Read<uint16_t>(directory, at + 10), Read<uint32_t>(directory, at + 20),
                                        Read<uint32_t>(directory, at + 24), Read<uint32_t>(directory, at + 42) });
            at += 46 + nameLength + extraLength + commentLength;
        }
        if (entries.size() != std::size(NvidiaFiles))
        {
            spdlog::error("PtFiles: the Streamline zip has {} of the {} files", entries.size(), std::size(NvidiaFiles));
            return false;
        }

        uint64_t total = 0;
        for (const auto& entry : entries)
            total += entry.packed;
        g_total = total;

        for (const auto& entry : entries)
        {
            std::vector<uint8_t> header;
            if (!http.Get(NvidiaZip, entry.local, entry.local + 29,
                          [&](const uint8_t* b, size_t n) { header.insert(header.end(), b, b + n); return true; }) ||
                Read<uint32_t>(header, 0) != 0x04034B50)
                return false;
            const uint64_t dataAt = entry.local + 30ull + Read<uint16_t>(header, 26) + Read<uint16_t>(header, 28);

            std::vector<uint8_t> packed;
            packed.reserve(entry.packed);
            if (!http.Get(NvidiaZip, static_cast<int64_t>(dataAt), static_cast<int64_t>(dataAt + entry.packed - 1), Collect(packed)))
                return false;

            std::vector<uint8_t> data;
            if (entry.method == 0)
                data = std::move(packed);
            else if (entry.method == 8)
            {
                data.reserve(entry.size);
                if (!Inflater(packed, data).Run() || data.size() != entry.size)
                {
                    spdlog::error("PtFiles: {} did not inflate", entry.file->source);
                    return false;
                }
            }
            else
            {
                spdlog::error("PtFiles: {} is packed with method {}", entry.file->source, entry.method);
                return false;
            }
            if (!Store(*entry.file, data))
                return false;
        }
        return true;
    }

    void Download()
    {
        const bool nvidia = Nvidia();
        spdlog::info("PtFiles: downloading the {} runtimes from {}", nvidia ? "NVIDIA Streamline / DLSS" : "AMD FidelityFX",
            nvidia ? "NVIDIA's Streamline 2.14.16 release" : "AMD's FidelityFX SDK 2.4.0 repository");
        Http http;
        const bool ok = nvidia ? DownloadNvidia(http) : DownloadAmd(http);
        g_state = ok ? PtFilesState::Done : PtFilesState::Failed;
        spdlog::info("PtFiles: download {}", ok ? "complete, a restart loads the files" : "FAILED");
    }

    HWND GameWindow()
    {
        struct Search
        {
            DWORD pid;
            HWND  found;
        } search{ GetCurrentProcessId(), nullptr };
        EnumWindows([](HWND window, LPARAM param) -> BOOL {
            auto& s = *reinterpret_cast<Search*>(param);
            DWORD pid = 0;
            GetWindowThreadProcessId(window, &pid);
            if (pid != s.pid || !IsWindowVisible(window) || GetWindow(window, GW_OWNER))
                return TRUE;
            s.found = window;
            return FALSE;
        }, reinterpret_cast<LPARAM>(&search));
        return search.found;
    }
}

PtFilesStatus PtFiles_Status()
{
    std::call_once(g_checked, [] {
        if (AllPresent())
            g_state = PtFilesState::Present;
        spdlog::info("PtFiles: {} runtimes {}", Nvidia() ? "NVIDIA" : "AMD", AllPresent() ? "present" : "missing");
    });
    const auto state = g_state.load();
    const uint64_t total = std::max<uint64_t>(g_total, 1);
    return { state, static_cast<int>(std::min<uint64_t>(g_received * 100 / total, 100)) };
}

const wchar_t* PtFiles_Vendor()
{
    return Nvidia() ? L"NVIDIA" : L"AMD";
}

uint32_t PtFiles_DownloadMB()
{
    return Nvidia() ? NvidiaMB : AmdMB;
}

void PtFiles_StartDownload()
{
    PtFiles_Status();
    auto expected = g_state.load();
    if (expected == PtFilesState::Downloading || !g_state.compare_exchange_strong(expected, PtFilesState::Downloading))
        return;
    g_received = 0;
    g_total = 1;
    std::thread(Download).detach();
}

void PtFiles_Restart()
{
    wchar_t exe[MAX_PATH]{};
    GetModuleFileNameW(nullptr, exe, MAX_PATH);
    std::wstring commandLine = GetCommandLineW();

    SetEnvironmentVariableW(WaitPidVariable, std::to_wstring(GetCurrentProcessId()).c_str());
    STARTUPINFOW startup{ sizeof(startup) };
    PROCESS_INFORMATION process{};
    const bool started = CreateProcessW(exe, commandLine.data(), nullptr, nullptr, FALSE, 0, nullptr, nullptr, &startup, &process);
    SetEnvironmentVariableW(WaitPidVariable, nullptr);
    if (!started)
    {
        spdlog::error("PtFiles: could not start the game again ({})", GetLastError());
        return;
    }
    CloseHandle(process.hThread);
    CloseHandle(process.hProcess);

    spdlog::info("PtFiles: restarting the game");
    if (auto window = GameWindow())
        PostMessageW(window, WM_CLOSE, 0, 0);
    else
        spdlog::error("PtFiles: the game's window was not found, close the game to restart");
}

// A copy started by PtFiles_Restart waits here for the one that started it to end
FEATURE(PreInit, PtRestartWait)
{
    wchar_t text[32]{};
    if (!GetEnvironmentVariableW(WaitPidVariable, text, static_cast<DWORD>(std::size(text))))
        return;
    SetEnvironmentVariableW(WaitPidVariable, nullptr);

    const DWORD pid = wcstoul(text, nullptr, 10);
    if (HANDLE previous = OpenProcess(SYNCHRONIZE, FALSE, pid))
    {
        const DWORD waited = WaitForSingleObject(previous, 60000);
        CloseHandle(previous);
        spdlog::info("PtRestartWait: the previous copy (PID {}) {}", pid, waited == WAIT_OBJECT_0 ? "ended" : "is still running after 60 s");
    }
}
