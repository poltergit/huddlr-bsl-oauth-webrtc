FROM ubuntu:24.04
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates wget \
 && wget -q https://github.com/bonezegei/Bonezegei_Scripting_Language/raw/refs/heads/main/Release/Latest/Bonezegei-x86.deb \
 && apt-get install -y ./Bonezegei-x86.deb && rm Bonezegei-x86.deb \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY . .
RUN bzg install && chmod +x start.sh
CMD ["./start.sh"]