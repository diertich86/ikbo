Justificacíon Técnicas

1. Estructura Arquitectónica se decide por una arquitectura de Microservicios con API Gateway debido a:
 - Escalabilidad diferenciada. Los componentes clave (clientes, proveedores, solicitudes, ofertas) tienen patrones de carga distintos.
 Por ejemplo, el módulo de ofertas podría escalar horizontalmente durante picos de negociación, mientras que el de usuarios crece más lentamente.
 - Desarrollo ágil. Equipos especializados pueden trabajar en paralelo (ej: frontend, móvil, backend).
 - Un fallo en el servicio de notificaciones no afectaría la creación de solicitudes.


2. Seguridad, Autenticación, Autorización y Transacciones
 - JWT (JSON Web Tokens) con OAuth 2.0
 - HTTPS
 - Almacenamiento de contraseñas con bcrypt

3. Escalabilidad
 - Vertical Aumentar recursos (CPU/RAM) en servicios críticos.
 - Horizontal para orquestar contenedores
 - Base de Datos:
    - PostgreSQL (relacional) Para datos estructurados (usuarios, solicitudes).
	- MongoDB (opcional) Para logs de auditoría o datos no estructurados (ej: histórico de negociaciones)


Conclusión
La arquitectura de microservicios con API Gateway ofrece la flexibilidad necesaria para escalar componentes 
de forma independiente, mientras que el enfoque en seguridad JWT garantiza integridad en las operaciones críticas.
El uso de bases de datos escalables como PostgreSQL permite manejar crecimiento sostenible.