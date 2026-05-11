# Use an official Python runtime as a parent image
FROM python:3.9-slim

# Set the working directory to /app
WORKDIR /app

# Copy all the files from the current directory into the container at /app
COPY . /app

# Install any needed packages specified in requirements.txt
RUN pip install --no-cache-dir pyusb psutil

# Grant rights to communicate with USB devices
RUN useradd -m -G plugdev pythonuser
USER pythonuser

# Expose any ports your app needs, e.g. 80 for http
# No specific port exposed in this case, but if you have a web interface, you would expose it here

# Define the command to run in the container at startup
CMD ["/bin/sh", "-c", "python cpu_cooler.py"]