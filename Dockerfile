# Use the official Python 3.11 slim image as the base image
FROM python:3.11-slim

# Set the working directory in the container to /app
WORKDIR /app


# Copy dependencies file from my current location to /app in the container
COPY requirements.txt .

# Install dependencies from requirements.txt into the container
RUN pip install \
    --no-cache-dir \
    -r requirements.txt

# copy everything from the current directory to /app in the container 
# models, api.py, app.py, Dockerfile, loan_model.py, requirements.txt, start.sh will be copied to /app in the container
COPY . .

# Make the start.sh script executable
RUN chmod +x start.sh

# Expose ports 8501 and 8000 for the container to communicate with the outside world
EXPOSE 8501 8000

# As 2 cmd files are not allowed in a Dockerfile, we will use start.sh (Shell Script) to run both streamlit and fastapi
CMD ["./start.sh"]