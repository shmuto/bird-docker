FROM debian:stable-slim

# Argument for BIRD version, mandatory
ARG BIRD_VERSION
RUN if [ -z "$BIRD_VERSION" ]; then \
        echo "Error: BIRD_VERSION is not set." >&2; \
        exit 1; \
    fi

# Install build and runtime dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libncurses-dev \
    libreadline-dev \
    flex \
    bison \
    wget \
    ca-certificates \
    libncurses6 \
    libreadline8 \
    inetutils-ping \
    tcpdump \
    iproute2 \
    && rm -rf /var/lib/apt/lists/*

# Download, compile, and install BIRD with the correct default runstate directory
WORKDIR /tmp
RUN wget -O bird.tar.gz https://bird.network.cz/download/bird-${BIRD_VERSION}.tar.gz && \
    tar -xzf bird.tar.gz && \
    cd bird-${BIRD_VERSION} && \
    ./configure --runstatedir=/usr/local/var/run/bird && \
    make && \
    make install

# Create a non-root user for BIRD
RUN addgroup --system bird && adduser --system --ingroup bird bird

# Create a dedicated directory for the bird socket and give ownership to the bird user
RUN mkdir -p /usr/local/var/run/bird && chown bird:bird /usr/local/var/run/bird

# Clean up build dependencies and downloaded files
RUN apt-get purge -y --auto-remove \
    build-essential \
    libncurses-dev \
    libreadline-dev \
    flex \
    bison \
    wget \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && rm -rf /tmp/*

# Switch to the non-root user
USER bird

# Set the entrypoint to run BIRD in the foreground
ENTRYPOINT ["/usr/local/sbin/bird"]

# Default command
CMD ["-d", "-c", "/usr/local/etc/bird.conf"]
