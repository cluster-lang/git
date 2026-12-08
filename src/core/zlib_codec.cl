// Git zlib loose-object & packfile compression/decompression via Cluster std/compress

import "std/compress"

fn git_zlib_compress(&raw: vector[int]) -> vector[int]:
    return zlib_compress(raw)

fn git_zlib_decompress(&zl: vector[int]) -> vector[int]:
    return zlib_decompress(zl)

fn git_crc32(&data: vector[int]) -> int:
    return crc32(data)
