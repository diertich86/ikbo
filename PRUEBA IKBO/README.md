## Configuración del Backend
1. Crear directorio del proyecto:
mkdir supplier-client-system
cd supplier-client-system
mkdir backend
cd backend

2. Inicializar proyecto Node.js:
npm init -y

3. Instalar dependencias:
npm install express cors helmet morgan dotenv bcryptjs jsonwebtoken pg express-rate-limit express-validator

4. Instalar dependencias de desarrollo:
npm install -D nodemon jest

5. Crear estructura de carpetas:
mkdir config middleware routes
touch server.js .env

6. Configurar la base de datos PostgreSQL:
# Instalar PostgreSQL (Ubuntu/Debian)
sudo apt update
sudo apt install postgresql postgresql-contrib

# Crear usuario y base de datos
sudo -u postgres psql
CREATE USER tu_usuario WITH PASSWORD 'tu_password';
CREATE DATABASE supplier_client_system OWNER tu_usuario;
GRANT ALL PRIVILEGES ON DATABASE supplier_client_system TO tu_usuario;
\q

7. Ejecutar el schema SQL en PostgreSQL:
psql -h localhost -U tu_usuario -d supplier_client_system -f schema.sql

8. Configurar el archivo .env con tus credenciales

9. Iniciar el servidor:
npm run dev

## Configuración del Frontend

1. Crear proyecto Vue.js:
cd ..
npm create vue@latest frontend
cd frontend

2. Instalar dependencias adicionales:
npm install vue-router@4 axios pinia @vueuse/core

3. Instalar Tailwind CSS:
npm install -D tailwindcss postcss autoprefixer
npx tailwindcss init -p

4. Configurar Tailwind CSS:
# tailwind.config.js
module.exports = {
  content: [
    "./index.html",
    "./src/**/*.{vue,js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {},
  },
  plugins: [],
}

# src/style.css
@tailwind base;
@tailwind components;
@tailwind utilities;

5. Configurar el archivo .env

6. Iniciar el servidor de desarrollo:
npm run dev

## Scripts útiles para desarrollo

# Backend - package.json scripts
"scripts": {
  "start": "node server.js",
  "dev": "nodemon server.js",
  "db:reset": "psql -h localhost -U tu_usuario -d supplier_client_system -f reset_db.sql",
  "db:seed": "node seeds/seedData.js"
}

# Frontend - package.json scripts  
"scripts": {
  "dev": "vite",
  "build": "vite build",
  "preview": "vite preview",
  "lint": "eslint src --ext .vue,.js,.jsx,.cjs,.mjs --fix"
}