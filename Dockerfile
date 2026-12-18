FROM aquasec/trivy:0.77.0 AS trivy
FROM jenkins/jenkins:lts-jdk17

USER root

#Instalar dependências
RUN apt-get update && apt-get install -y \
    python3 \
    python3-pip \
    python3-venv \
    wget \
    curl \
    jq \
    git \
    unzip \
    docker.io \
    && rm -rf /var/lib/apt/lists/*

# Instalar ferramentas de segurança Python
RUN pip3 install --no-cache-dir --break-system-packages \
    bandit==1.7.8 \
    pip-audit==2.7.3 \
# Temos de instalar "uv" pq o linkding não tem requirements.txt
    uv              

# Instalar o Gitleaks
RUN wget -q https://github.com/gitleaks/gitleaks/releases/download/v8.18.4/gitleaks_8.18.4_linux_x64.tar.gz \
    && tar -xzf gitleaks_8.18.4_linux_x64.tar.gz \
    && mv gitleaks /usr/local/bin/ \
    && rm gitleaks_8.18.4_linux_x64.tar.gz

#Instalar o docker.io
RUN apt-get update && apt-get install -y \
    python3 python3-pip python3-venv \
    wget curl jq git unzip docker.io \
    && rm -rf /var/lib/apt/lists/*

# Instalar o Trivy
COPY --from=trivy /usr/local/bin/trivy /usr/local/bin/trivy
RUN trivy --version 

USER jenkins