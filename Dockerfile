# =============================================================================
# FFmpeg minimo para o Flips — gera DOIS binarios estaticos:
#   - ffmpeg.exe  (Windows x64, cross-compile via mingw-w64)
#   - ffmpeg      (Linux x64, nativo)
# Ambos com o MESMO conjunto de codecs/filtros (secao 4 de FFMPEG_BUILD_MINIMO.md).
# Todas as dependencias estao FIXADAS por versao/commit p/ builds reproduziveis.
# Build:  build.bat   (saida em out\: ffmpeg.exe + ffmpeg + licenses + test-assets)
# =============================================================================

# -----------------------------------------------------------------------------
# BASE: toolchains + download de TODAS as fontes (fixadas) uma unica vez
# -----------------------------------------------------------------------------
FROM ubuntu:24.04 AS base

RUN echo 'Acquire::Retries "5";' > /etc/apt/apt.conf.d/80-retries \
    && apt-get update && apt-get install -y --no-install-recommends \
        gcc-mingw-w64-x86-64 g++-mingw-w64-x86-64 \
        gcc g++ libc6-dev \
        make nasm yasm pkg-config git curl ca-certificates xz-utils bzip2 \
        ffmpeg \
    && rm -rf /var/lib/apt/lists/*

# Libs de midia fixadas por versao; x264 acompanha o branch "stable" (a pedido).
ENV ZLIB_VERSION=1.3.1 \
    LIBVPX_VERSION=1.15.0 \
    OPUS_VERSION=1.5.2 \
    FFMPEG_TAG=n7.1.1 \
    X264_BRANCH=stable

WORKDIR /dist
RUN curl -fsSL --retry 5 --retry-all-errors -o zlib.tar.gz   https://github.com/madler/zlib/releases/download/v${ZLIB_VERSION}/zlib-${ZLIB_VERSION}.tar.gz \
 && curl -fsSL --retry 5 --retry-all-errors -o libvpx.tar.gz https://github.com/webmproject/libvpx/archive/refs/tags/v${LIBVPX_VERSION}.tar.gz \
 && curl -fsSL --retry 5 --retry-all-errors -o opus.tar.gz   https://github.com/xiph/opus/releases/download/v${OPUS_VERSION}/opus-${OPUS_VERSION}.tar.gz \
 && curl -fsSL --retry 5 --retry-all-errors -o ffmpeg.tar.gz https://github.com/FFmpeg/FFmpeg/archive/refs/tags/${FFMPEG_TAG}.tar.gz \
 && git clone --depth 1 --branch ${X264_BRANCH} https://github.com/mirror/x264.git x264

# Macro comum do configure do FFmpeg (identico p/ Win e Linux) via arquivo.
RUN printf '%s\n' \
    '--disable-everything' \
    '--disable-doc --disable-htmlpages --disable-manpages --disable-podpages --disable-txtpages' \
    '--disable-ffplay --disable-ffprobe' \
    '--disable-network --disable-devices --disable-autodetect' \
    '--disable-debug --enable-small' \
    '--enable-gpl --enable-libx264 --enable-libvpx --enable-libopus --enable-zlib' \
    '--enable-decoder=h264,hevc,vp9,vp8,av1,mpeg4,mpeg2video,mpeg1video,mjpeg,msmpeg4v3,wmv1,wmv2,wmv3,vc1,flv,theora,prores,png,apng,gif,bmp,tiff,webp' \
    '--enable-decoder=aac,mp3,ac3,eac3,flac,vorbis,opus,alac,pcm_s16le,pcm_s24le,pcm_u8,pcm_f32le,wmav1,wmav2' \
    '--enable-encoder=libx264,libvpx_vp8,libvpx_vp9,libopus,aac,png,pcm_s16le' \
    '--enable-demuxer=mov,matroska,avi,flv,asf,mpegts,mpegps,ogg,image2,image2pipe,image_png_pipe,image_gif_pipe,image_webp_pipe,image_bmp_pipe,image_jpeg_pipe,gif,wav,mp3,flac,aac,ac3,m4v,h264,hevc,mjpeg' \
    '--enable-muxer=mp4,mov,webm,matroska,image2,image2pipe,wav' \
    '--enable-parser=h264,hevc,vp9,vp8,av1,mpeg4video,mpegvideo,mjpeg,png,gif,aac,ac3,flac,vorbis,opus,vc1' \
    '--enable-filter=scale,pad,fps,format,aformat,split,palettegen,paletteuse,adelay,amix,aresample,anull,copy,setpts,asetpts,trim,atrim,volume,asetrate,acrusher,lowpass,highpass,aecho' \
    '--enable-protocol=file,pipe' \
    '--enable-bsf=h264_mp4toannexb,hevc_mp4toannexb,aac_adtstoasc,extract_extradata' \
    > /dist/ffmpeg-flags.txt

# -----------------------------------------------------------------------------
# WIN: cross-compile p/ Windows x64 -> ffmpeg.exe
# -----------------------------------------------------------------------------
FROM base AS win
ENV PREFIX=/opt/ffbuild-win \
    HOST=x86_64-w64-mingw32 \
    PKG_CONFIG_LIBDIR=/opt/ffbuild-win/lib/pkgconfig
WORKDIR /w

RUN tar xf /dist/zlib.tar.gz && cd zlib-${ZLIB_VERSION} \
    && CC=${HOST}-gcc AR=${HOST}-ar RANLIB=${HOST}-ranlib ./configure --prefix=${PREFIX} --static \
    && make -j"$(nproc)" && make install

RUN cp -r /dist/x264 x264 && cd x264 \
    && ./configure --host=${HOST} --cross-prefix=${HOST}- --prefix=${PREFIX} \
        --enable-static --disable-cli --disable-opencl \
        --disable-lavf --disable-swscale --disable-avs --disable-ffms --disable-gpac --disable-lsmash \
    && make -j"$(nproc)" && make install

RUN tar xf /dist/libvpx.tar.gz && cd libvpx-${LIBVPX_VERSION} \
    && CROSS=${HOST}- ./configure --target=x86_64-win64-gcc --prefix=${PREFIX} \
        --enable-static --disable-shared --enable-vp8 --enable-vp9 \
        --disable-examples --disable-tools --disable-docs --disable-unit-tests \
    && make -j"$(nproc)" && make install

RUN tar xf /dist/opus.tar.gz && cd opus-${OPUS_VERSION} \
    && ./configure --host=${HOST} --prefix=${PREFIX} --enable-static --disable-shared \
        --disable-doc --disable-extra-programs \
    && make -j"$(nproc)" && make install

RUN tar xf /dist/ffmpeg.tar.gz && cd FFmpeg-${FFMPEG_TAG} \
    && ./configure \
        --prefix=${PREFIX} \
        --cross-prefix=${HOST}- --arch=x86_64 --target-os=mingw32 \
        --pkg-config=pkg-config --pkg-config-flags=--static \
        --extra-cflags="-I${PREFIX}/include" \
        --extra-ldflags="-L${PREFIX}/lib -static -static-libgcc" \
        $(cat /dist/ffmpeg-flags.txt) \
    && make -j"$(nproc)" \
    && ${HOST}-strip ffmpeg.exe \
    && mkdir -p /out && cp ffmpeg.exe /out/

# Checagem de DLLs: so pode depender de DLL de sistema do Windows
RUN ${HOST}-objdump -p /out/ffmpeg.exe | grep "DLL Name" | tee /out/dll-deps.txt \
    && if grep -qiE "winpthread|libgcc|libstdc|zlib|vpx|opus|x264" /out/dll-deps.txt; then \
         echo "ERRO: ffmpeg.exe depende de DLL nao-sistema!" && exit 1; fi

# Licencas p/ distribuicao
RUN mkdir -p /out/licenses \
    && cp /w/FFmpeg-${FFMPEG_TAG}/LICENSE.md      /out/licenses/ffmpeg-LICENSE.md \
    && cp /w/FFmpeg-${FFMPEG_TAG}/COPYING.GPLv2   /out/licenses/GPL-2.0.txt \
    && cp /w/FFmpeg-${FFMPEG_TAG}/COPYING.GPLv3   /out/licenses/GPL-3.0.txt \
    && cp /w/x264/COPYING                         /out/licenses/x264-COPYING.txt \
    && cp /w/libvpx-${LIBVPX_VERSION}/LICENSE     /out/licenses/libvpx-LICENSE.txt \
    && cp /w/libvpx-${LIBVPX_VERSION}/PATENTS     /out/licenses/libvpx-PATENTS.txt \
    && cp /w/opus-${OPUS_VERSION}/COPYING         /out/licenses/opus-COPYING.txt \
    && cp /w/zlib-${ZLIB_VERSION}/LICENSE         /out/licenses/zlib-LICENSE.txt

# Assets de teste (gerados com o ffmpeg completo do apt)
RUN mkdir -p /out/test-assets && cd /out/test-assets \
    && ffmpeg -y -v error -f lavfi -i testsrc2=size=256x192:rate=12:duration=2 f%05d.png \
    && ffmpeg -y -v error -f lavfi -i sine=frequency=440:duration=2 -c:a pcm_s16le beep.wav \
    && ffmpeg -y -v error -f lavfi -i testsrc2=size=320x240:rate=24:duration=3 -f lavfi -i sine=frequency=330:duration=3 \
         -c:v libx264 -pix_fmt yuv420p -c:a aac -shortest sample.mp4 \
    && ffmpeg -y -v error -f lavfi -i testsrc2=size=320x240:rate=24:duration=3 \
         -c:v libx265 -pix_fmt yuv420p -tag:v hvc1 sample_hevc.mov \
    && ffmpeg -y -v error -f lavfi -i testsrc2=size=320x240:rate=24:duration=3 -f lavfi -i sine=frequency=550:duration=3 \
         -c:v libvpx-vp9 -crf 40 -b:v 0 -c:a libopus -shortest sample_vp9.webm

RUN { echo "FFmpeg ${FFMPEG_TAG} | zlib ${ZLIB_VERSION} | libvpx ${LIBVPX_VERSION} | opus ${OPUS_VERSION} | x264 ${X264_BRANCH}($(cd /w/x264 && git rev-parse --short HEAD))"; \
      echo "Data do build: $(date -u)"; \
      echo "ffmpeg.exe (Windows x64): $(stat -c%s /out/ffmpeg.exe) bytes"; } > /out/BUILD_INFO.txt

# -----------------------------------------------------------------------------
# LINUX: build nativo x64 -> ffmpeg  (libs estaticas; glibc dinamico)
# -----------------------------------------------------------------------------
FROM base AS linux
ENV PREFIX=/opt/ffbuild-linux \
    PKG_CONFIG_LIBDIR=/opt/ffbuild-linux/lib/pkgconfig
WORKDIR /l

RUN tar xf /dist/zlib.tar.gz && cd zlib-${ZLIB_VERSION} \
    && ./configure --prefix=${PREFIX} --static \
    && make -j"$(nproc)" && make install

RUN cp -r /dist/x264 x264 && cd x264 \
    && ./configure --prefix=${PREFIX} \
        --enable-static --disable-cli --disable-opencl \
        --disable-lavf --disable-swscale --disable-avs --disable-ffms --disable-gpac --disable-lsmash \
    && make -j"$(nproc)" && make install

RUN tar xf /dist/libvpx.tar.gz && cd libvpx-${LIBVPX_VERSION} \
    && ./configure --target=x86_64-linux-gcc --prefix=${PREFIX} \
        --enable-static --disable-shared --enable-vp8 --enable-vp9 \
        --disable-examples --disable-tools --disable-docs --disable-unit-tests \
    && make -j"$(nproc)" && make install

RUN tar xf /dist/opus.tar.gz && cd opus-${OPUS_VERSION} \
    && ./configure --prefix=${PREFIX} --enable-static --disable-shared \
        --disable-doc --disable-extra-programs \
    && make -j"$(nproc)" && make install

RUN tar xf /dist/ffmpeg.tar.gz && cd FFmpeg-${FFMPEG_TAG} \
    && ./configure \
        --prefix=${PREFIX} --arch=x86_64 --target-os=linux \
        --pkg-config=pkg-config --pkg-config-flags=--static \
        --extra-cflags="-I${PREFIX}/include" \
        --extra-ldflags="-L${PREFIX}/lib" \
        $(cat /dist/ffmpeg-flags.txt) \
    && make -j"$(nproc)" \
    && strip ffmpeg \
    && mkdir -p /out && cp ffmpeg /out/

# Registra dependencias dinamicas (esperado: so libs de sistema, ex.: libc, libm, pthread)
RUN { echo "ffmpeg (Linux x64): $(stat -c%s /out/ffmpeg) bytes"; echo "--- ldd ---"; ldd /out/ffmpeg || true; } > /out/BUILD_INFO_LINUX.txt

# -----------------------------------------------------------------------------
# EXPORT: junta os dois binarios (+ licencas, assets, infos) em /out
# -----------------------------------------------------------------------------
FROM scratch AS export
COPY --from=win   /out/ /
COPY --from=linux /out/ffmpeg              /ffmpeg
COPY --from=linux /out/BUILD_INFO_LINUX.txt /BUILD_INFO_LINUX.txt
