# Proyecto 1 · Mi web en AWS

Despliegue de la web de Librería Tinta en AWS Academy Learner Lab (us-east-1), con red propia, grupo de seguridad, servidor nginx en EC2, DNS ponderado con Route 53 y despliegue por script.

Alumno: Javier Díaz

## Arquitectura

![Arquitectura](img/arquitectura.png)

## B1. La red

| Recurso | Nombre | Configuración |
|---|---|---|
| VPC | libreria-vpc | 10.0.0.0/16 |
| Subred | libreria-publica | 10.0.1.0/24, us-east-1a, IP pública automática |
| Internet Gateway | libreria-igw | asociado a libreria-vpc |
| Tabla de rutas | libreria-rt-publica | 0.0.0.0/0 → libreria-igw, asociada a libreria-publica |

![VPC](img/b1-vpc.png)
![Subred](img/b1-subred.png)
![Internet Gateway](img/b1-igw.png)
![Tabla de rutas](img/b1-rutas.png)

## B2. Seguridad

Grupo `libreria-web-sg` en libreria-vpc. Entrada: HTTP 80 desde 0.0.0.0/0 y SSH 22 solo desde mi IP.

![Grupo de seguridad](img/b2-sg.png)

## B3. Servidor web

Instancia `libreria-web`: Amazon Linux 2023, t3.micro, par de claves vockey, subred libreria-publica, grupo libreria-web-sg, etiquetas Proyecto=P1 y Alumno=Javier Díaz. Instala nginx con [scripts/user-data1.sh](scripts/user-data1.sh).

![Lanzamiento](img/b3-lanzamiento.png)
![Instancia](img/b3-instancia.png)
![Etiquetas](img/b3-etiquetas.png)
![Seguridad de la instancia](img/b3-seguridad.png)
![Web en el navegador](img/b3-web.png)
![Conexión SSH](img/b3-ssh.png)

## Por qué la subred es pública y por qué SSH solo desde mi IP

La subred es pública porque su tabla de rutas envía 0.0.0.0/0 al Internet Gateway y asigna IP pública a las instancias, así que la web es accesible desde Internet. El SSH se limita a mi IP porque es el puerto de administración: abierto a todo el mundo recibiría intentos de acceso constantes, y solo yo necesito entrar al servidor.

## B4. Presupuesto

Estimación en AWS Pricing Calculator: https://calculator.aws/#/estimate?id=cade12822da1fa739a406be74c4a461ddf05c0ea

Un servidor t3.micro 24/7 en us-east-1 (Linux, 8 GiB gp3): 8,23 USD al mes (instancia On-Demand al 100 % y volumen gp3 de 8 GB). A esto se suma la IPv4 pública, que AWS cobra aparte (unos 3,65 USD/mes).

![Presupuesto](img/b4-presupuesto.png)

Se podría abaratar con una Savings Plan o instancia reservada a 1 año, o apagando el servidor fuera de horario si la web no necesita estar siempre activa.

## Nivel medio · DNS ponderado

Segundo servidor `libreria-web-2` en la misma VPC, subred y grupo de seguridad, con [scripts/user-data2.sh](scripts/user-data2.sh).

| Servidor | IP privada |
|---|---|
| libreria-web | IP_PRIVADA_1 |
| libreria-web-2 | IP_PRIVADA_2 |

Zona privada `libreria.lab` asociada a libreria-vpc, con dos registros A para `web.libreria.lab`:

| Identificador | Peso | Valor |
|---|---|---|
| servidor1 | 80 | IP privada servidor 1 |
| servidor2 | 20 | IP privada servidor 2 |

![Zona privada](img/m1-zona.png)
![Registros](img/m1-registros.png)

Comprobación desde una instancia de la VPC:

```
dig +short web.libreria.lab
for i in $(seq 1 20); do curl -s http://web.libreria.lab | grep -q "versión 2" && echo servidor2 || echo servidor1; done | sort | uniq -c
```

![dig y curl](img/m1-comprobacion.png)

### M2. Presupuesto actualizado

Dos servidores 24/7 y una zona de Route 53: ENLACE_CALCULADORA_2, ≈ COSTE_M €/$ al mes.

## Nivel avanzado · Despliegue con la CLI

[scripts/desplegar.sh](scripts/desplegar.sh) obtiene la VPC y la subred por su etiqueta Name, detecta mi IP pública, borra la instancia y el grupo de seguridad de ejecuciones anteriores (se puede ejecutar varias veces), crea el grupo con HTTP y SSH, lanza la instancia con `user-data1.sh`, espera a que esté en running y muestra la URL.

Uso (con `user-data1.sh` en la misma carpeta):

```
bash desplegar.sh
```

![Ejecución del script](img/av-script.png)
![Web desplegada](img/av-web.png)

## Uso de IA

Herramienta: Claude (Anthropic).

Prompts:

1. PROMPT_1
2. PROMPT_2

Error o propuesta incorrecta detectada: ERROR_Y_COMO_LO_COMPROBE

Nombres de la consola: el p()to claude me indicó el menú «Gateways de internet» y la opción «Gateway de internet», pero en mi consola en español se llama «Puertas de enlace de Internet», y la opción «solo salida» no valía. Lo detecté porque no encontraba el menú, lo comprobé en la propia consola y elegí la opción correcta.

Presupuesto: tambien estimó unos 12 USD/mes de memoria. Al usar la AWS Pricing Calculator me salió primero 3,80 (tenía marcado Compute Savings Plans de 3 años por defecto) y, cambiando a On-Demand con 8 GB de EBS, 8,23 USD. La diferencia con los 12 USD es la IPv4 pública, que el calculador no suma. Lo comprobé con el desglose y lo anoté en el README.

Prompts

«Necesito entregar este proyecto [enunciado de AWS Academy y los PDFs adjuntos]. Ayúdame a hacerlo.» De ahí salieron los scripts user-data1.sh, user-data2.sh y desplegar.sh, el diagrama y el README.
«Ayúdame a hacer todo lo que pide este enunciado, pero guiándome paso a paso», "le hiba pasando capturas para que me dijera si iba bien".
