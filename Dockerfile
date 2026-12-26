FROM julia:1.10 AS julia_lts

FROM ghcr.io/ricosjp/monolish/oss:0.16.3

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y \
    build-essential \
    ca-certificates \
    curl \
    nano \
    htop \
    git \
    wget \
    && \
    apt-get clean && rm -rf /var/cache/apt/archives/* /var/lib/apt/lists/* # clean up

# Use Julia 1.10 so the container can resolve current CxxWrap releases.
COPY --from=julia_lts /usr/local/julia /usr/local/julia
# Build monolish and the CxxWrap module with the same GNU toolchain as
# the native Julia CI jobs. The base image sets CC and CXX to Clang.
ENV CC=gcc CXX=g++
ENV PATH="/usr/local/julia/bin:${PATH}"

# Install basic packages on default environment
RUN julia -e 'using Pkg; Pkg.add("Revise")'

WORKDIR /work
ENV JULIA_PROJECT=/work

COPY Project.toml /work/
RUN mkdir /work/src/ && echo "module Gomalish; end" >> /work/src/Gomalish.jl

RUN julia -e 'using Pkg; Pkg.instantiate(); Pkg.precompile()'
