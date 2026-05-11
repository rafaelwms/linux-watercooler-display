# CPU Cooler Display Controller

*[Português](#português) | [English](#english)*

An automated script to control USB CPU temperature displays on Linux systems. Supports both Docker and Native (Python) execution.

---

## English

### 📋 Prerequisites

- Linux system (udev rules required)
- USB temperature display device (VID: 0xaa88, PID: 0x8666)
- sudo access (only for initial permission setup)
- **For Docker setup (Recommended):** Docker and Docker Compose installed
- **For Native setup:** Python 3.6+ and systemd

### 🚀 Automatic Installation

To install on a new machine, simply clone the repository and run the install script. It will ask if you prefer the Docker or Native installation.

```bash
git clone [https://github.com/rafaelwms/linux-watercooler-display](https://github.com/rafaelwms/linux-watercooler-display) cpu-cooler
cd cpu-cooler
./install.sh
```

#### What the script does:

1. **Automatic CPU detection**: Automatically identifies if you have an Intel CPU (coretemp) or AMD (k10temp) via Linux hwmon.
2. **Permission configuration**: Installs udev rules for USB device access (requires sudo).
3. **Setup method selection**:
   - **Docker:** Generates a `docker-compose.yml` with the correct sensor mapped and starts the container.
   - **Native:** Creates a Python virtual environment, installs dependencies, and configures a systemd service to start on boot.

### 🛠️ Useful Commands

**If you installed via Docker:**

```bash
# View real-time logs
docker logs -f watercooler-display

# Stop the service
docker compose down

# Start the service
docker compose up -d
```

**If you installed via Native (systemd):**

```bash
# Check service status
systemctl --user status cpu-cooler.service

# View real-time logs
journalctl --user -u cpu-cooler.service -f
```

### 🗑️ Uninstallation

To completely remove the CPU cooler service (Docker or Native) and all configurations:

```bash
./uninstall.sh
```

---

## Português

### 📋 Pré-requisitos

- Sistema Linux (necessário para regras udev)
- Dispositivo USB de display de temperatura (VID: 0xaa88, PID: 0x8666)
- Acesso sudo (apenas para configuração inicial de permissões)
- **Para instalação via Docker (Recomendado):** Docker e Docker Compose instalados
- **Para instalação Nativa:** Python 3.6+ e systemd

### 🚀 Instalação Automática

Para instalar em uma máquina nova, simplesmente clone o repositório e rode o script. Ele perguntará se você prefere rodar via Docker ou via Python Nativo.

```bash
git clone [https://github.com/rafaelwms/linux-watercooler-display](https://github.com/rafaelwms/linux-watercooler-display) cpu-cooler
cd cpu-cooler
./install.sh
```

#### O que o script faz:

1. **Detecção automática do processador**: Identifica automaticamente via hardware monitor do Linux se você tem CPU Intel (coretemp) ou AMD (k10temp).
2. **Configuração de permissões**: Instala regras udev para acesso ao dispositivo USB (requer sudo).
3. **Seleção de ambiente**:
   - **Docker:** Gera um arquivo `docker-compose.yml` já com o sensor correto e sobe o container em segundo plano.
   - **Nativo:** Cria um ambiente virtual Python, instala as dependências e cria um serviço systemd para iniciar junto com o sistema.

### 🛠️ Comandos Úteis

**Se você instalou via Docker:**

```bash
# Ver logs em tempo real
docker logs -f watercooler-display

# Parar o serviço
docker compose down

# Iniciar o serviço
docker compose up -d
```

**Se você instalou Nativo (systemd):**

```bash
# Verificar status do serviço
systemctl --user status cpu-cooler.service

# Ver logs em tempo real
journalctl --user -u cpu-cooler.service -f
```

### 🗑️ Desinstalação

Para remover completamente o serviço (Docker ou Nativo) e todas as configurações:

```bash
./uninstall.sh
```

---

## 📜 Documentação Original

This script captures the CPU temperature and shows it on Water Cooler displays on Linux.
Since the manufacturer supplies a software only for Windows.

Tested with:
- Water Cooler Husky Glacier
- Rise Mode Water Cooler Aura Ice ARGB