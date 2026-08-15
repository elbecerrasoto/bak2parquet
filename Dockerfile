FROM mcr.microsoft.com/mssql/server:2022-latest

USER root

# Setup environment for SQL Server
ENV ACCEPT_EULA=Y
ENV SA_PASSWORD=1234

# Install dependencies
RUN apt-get update && \
    apt-get install -y python3 python3-pip && \
    pip3 install --no-cache-dir pandas sqlalchemy pyodbc pyarrow && \
    apt-get clean

WORKDIR /usr/src/app

COPY requirements.txt .
RUN pip3 install --no-cache-dir -r requirements.txt
