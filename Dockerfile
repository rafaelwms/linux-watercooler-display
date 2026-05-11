# Use an official Python runtime as a parent image
FROM python:3.9-slim

# Set the working directory to /app
WORKDIR /app

# [CORREÇÃO] Instala a libusb-1.0 necessária para o backend do PyUSB
RUN apt-get update && apt-get install -y \
    libusb-1.0-0 \
    && rm -rf /var/lib/apt/lists/*

# Copy all the files from the current directory into the container at /app
# Otimização: copiar apenas o necessário evita rebuilds pesados
COPY cpu_cooler.py .

# Install any needed packages specified in requirements.txt
RUN pip install --no-cache-dir pyusb psutil

# [AJUSTE] Para controle de hardware via USB em containers, 
# rodar como root simplifica a comunicação com o barramento do host.
# Se preferir usar usuário comum, precisará de mapeamento de GID complexo.
USER root

# Define the command to run in the container at startup
# Removi o /bin/sh para o Python receber sinais de parada (SIGTERM) direto
CMD ["python", "cpu_cooler.py"]