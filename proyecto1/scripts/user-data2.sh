#!/bin/bash
dnf install -y nginx
systemctl enable --now nginx

cat > /usr/share/nginx/html/index.html <<HTML
<!doctype html>
<html lang="es">
<head>
  <meta charset="utf-8">
  <title>Librería Tinta · Servidor 2</title>
  <style>
    body { font-family: Georgia, serif; max-width: 640px; margin: 3rem auto; padding: 0 1rem; color: #1f3a5f; background: #f4f1ea; }
    h1 { border-bottom: 2px solid #2b2b2b; padding-bottom: .3rem; }
  </style>
</head>
<body>
  <h1>Librería Tinta <small>(servidor 2)</small></h1>
  <p>Tu librería de barrio. Estás viendo la versión 2 de la web.</p>
  <h2>Horario</h2>
  <p>Lunes a viernes: 10:00 a 14:00 y 17:00 a 20:30<br>Sábados: 10:00 a 14:00</p>
  <h2>Dónde estamos</h2>
  <p>Calle del Olivo, 14 · 28012 Madrid</p>
  <h2>Recomendación del mes</h2>
  <p><em>Patria</em>, de Fernando Aramburu.</p>
  <hr>
  <small>Desplegado por Javier Díaz en el servidor $(hostname) el $(date '+%d/%m/%Y %H:%M')</small>
</body>
</html>
HTML
