FROM python:3.11-slim

WORKDIR /app

# Install system dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    libgomp1 \
    libopenblas-dev \
    poppler-utils \
    tesseract-ocr \
    jq \
    && rm -rf /var/lib/apt/lists/*

# Copy requirements file
COPY requirements_minimal.txt .

# Upgrade pip first
RUN pip install --upgrade pip

# Install CPU PyTorch
RUN pip install --no-cache-dir torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cpu

# Upgrade LangChain and related packages to latest versions
RUN pip install --no-cache-dir --upgrade \
    langchain \
    langchain-core \
    langchain-openai \
    langchain-community \
    langchain-huggingface \
    langchain-text-splitters \
    langchain-groq

# Install the rest of the requirements
RUN pip install --no-cache-dir -r requirements_minimal.txt

# Copy the .env file
COPY .env .env

# Copy the rest of the application
COPY . .

# Expose Jupyter port
EXPOSE 8888

# Start Jupyter Lab
CMD ["jupyter", "lab", "--ip=0.0.0.0", "--port=8888", "--no-browser", "--allow-root", "--NotebookApp.token=''"]