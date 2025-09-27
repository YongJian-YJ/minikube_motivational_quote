# Use an official Python image
FROM python:3.11-slim

# Set work directory
WORKDIR /app

# Copy requirements (if you have) and install
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy app code
COPY . .

# Expose the port your app runs on
EXPOSE 5000

# Run the app
CMD ["python", "app.py"]

