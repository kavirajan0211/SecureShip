# SecureShip

SecureShip is a containerized application built using a DevSecOps approach.

## Architecture

- Frontend: HTML, CSS, JavaScript, Nginx
- Backend: Python, Flask, Gunicorn
- Database: MySQL 8.4
- Containerization: Docker
- Container orchestration: Docker Compose

## Project Structure

```text
secureship/
├── frontend/
│   ├── index.html
│   ├── style.css
│   ├── script.js
│   ├── nginx.conf
│   ├── Dockerfile
│   └── .dockerignore
├── backend/
│   ├── app.py
│   ├── db.py
│   ├── requirements.txt
│   ├── Dockerfile
│   └── .dockerignore
├── database/
│   └── init.sql
├── docker-compose.yml
├── .env
├── .gitignore
└── README.md
