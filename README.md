# Sistema Experto Prolog para Asesoría de Hardware

Sistema experto web que recomienda una configuración de hardware compatible a partir de las necesidades del usuario: presupuesto, uso principal, resolución objetivo, nivel de multitarea, tipo de almacenamiento y posibilidad de actualización futura.

La inferencia se realiza con SWI-Prolog. La interfaz HTML/CSS/JS consume un endpoint HTTP local y muestra la combinación recomendada de componentes:

- Procesador
- Memoria RAM
- GPU
- Placa base

Además, incluye un módulo de explicación: no solo entrega el resultado, también dice por qué llegó a esa conclusión mediante hechos observados, reglas activadas, pesos calculados y componentes elegidos.

## Ejecución

Requisitos:

- SWI-Prolog instalado.
- Navegador web moderno.

Arranque:

```bash
./start.sh
```

Puerto por defecto:

```text
http://localhost:8090/index.html
```

Para usar otro puerto:

```bash
PORT=9000 ./start.sh
```

## Arquitectura

El proyecto separa claramente la base de conocimiento, el motor de inferencia, el módulo de explicaciones y el servidor web.

```text
index.html / style.css / app.js
        |
        v
GET /recomendar
        |
        v
server.pl
        |
        +--> motor_inferencia.pl
        |       |
        |       +--> base_conocimiento.pl
        |
        +--> explicaciones.pl
                |
                +--> motor_inferencia.pl + base_conocimiento.pl
```

Archivos principales:

- `base_conocimiento.pl`: configuraciones, componentes compatibles y reglas de peso.
- `motor_inferencia.pl`: carga hechos dinámicos, calcula compatibilidad y selecciona la mejor configuración.
- `explicaciones.pl`: genera la explicación y la traza Prolog que se muestra en la interfaz.
- `server.pl`: servidor HTTP, endpoint `/recomendar` y archivos estáticos.
- `tests/test_hardware.pl`: pruebas automatizadas con casos esperados.

## Base de conocimiento

La regla central es `peso(Configuracion, Criterio, Peso)`. Cada configuración suma puntos cuando un criterio observado del usuario coincide con sus condiciones ideales.

Ejemplos:

```prolog
peso(gaming_1080p, presupuesto_medio, 20).
peso(gaming_1080p, uso_gaming, 30).
peso(diseno_creativo, uso_diseno, 30).
peso(workstation_4k, resolucion_4k, 25).
```

La compatibilidad de componentes se modela con `componente/3`:

```prolog
componente(gaming_1080p, procesador, 'AMD Ryzen 5 5600').
componente(gaming_1080p, ram, '16 GB DDR4 3200 MHz').
componente(gaming_1080p, gpu, 'NVIDIA GeForce RTX 4060 8 GB').
componente(gaming_1080p, placa_base, 'B550M').
```

Hay 36 reglas de peso, suficientes para distinguir perfiles de oficina, gaming 1080p, gaming 1440p, diseño creativo y workstation 4K.

## Motor de inferencia

El flujo lógico es:

1. Recibe parámetros HTTP desde la interfaz.
2. Traduce cada parámetro a un hecho interno.
3. Limpia la memoria dinámica con `retractall(hecho(_))`.
4. Inserta los hechos de la consulta con `assertz(hecho(...))`.
5. Para cada configuración, busca coincidencias entre `peso/3` y `hecho/1`.
6. Suma los pesos coincidentes.
7. Calcula el porcentaje de compatibilidad.
8. Ordena los resultados y selecciona la configuración con mayor porcentaje.
9. Recupera procesador, RAM, GPU y placa base con `componente/3`.
10. Genera una traza de explicación para la interfaz.

## Endpoint

Ejemplo:

```bash
curl 'http://localhost:8090/recomendar?presupuesto=alto&uso=diseno&resolucion=4k&multitarea=alta&almacenamiento=rapido&actualizacion=si'
```

Respuesta resumida esperada:

```json
{
  "mejor": "workstation_4k",
  "componentes": {
    "procesador": "AMD Ryzen 9 7900X",
    "ram": "64 GB DDR5",
    "gpu": "NVIDIA GeForce RTX 4080 Super 16 GB",
    "placa_base": "X670E"
  }
}
```

La respuesta real incluye todas las configuraciones, porcentajes, razones y traza completa.

## Pruebas

Ejecutar:

```bash
swipl -q -s run_tests.pl
```

Casos cubiertos:

- Verifica que la base de conocimiento tenga al menos 30 reglas.
- Usuario gaming 1080p con presupuesto medio recomienda `gaming_1080p`.
- Usuario de diseño 4K con presupuesto alto recomienda `workstation_4k`.
- Usuario de oficina con presupuesto bajo recomienda `oficina_basica`.
- Verifica que la memoria dinámica de hechos se limpie entre consultas.
- Verifica que `compatibilidad/3` devuelva los hechos coincidentes esperados.

## Predicados principales

- `configuraciones/1`: lista las configuraciones disponibles.
- `componente/3`: define procesador, RAM, GPU y placa base compatibles por configuración.
- `peso/3`: define el peso de un criterio para una configuración.
- `peso_maximo/2`: calcula el máximo posible de una configuración.
- `hecho_presupuesto/2`, `hecho_uso/2`, `hecho_resolucion/2`, `hecho_multitarea/2`, `hecho_almacenamiento/2`, `hecho_actualizacion/2`: traducen entradas del usuario a hechos internos.
- `cargar_hechos/6`: carga los hechos dinámicos de una consulta.
- `hecho/1`: hecho dinámico activo en la consulta actual.
- `compatibilidad/3`: calcula porcentaje y criterios coincidentes para una configuración.
- `calcular_entrada/2`: empaqueta una configuración como `Configuracion-Porcentaje-Razones`.
- `recomendar/8`: calcula todas las compatibilidades ordenadas y devuelve la mejor configuración.
- `todas_compatibilidades/8`: devuelve compatibilidades en el orden base.
- `traza_json/9`: construye los bloques de explicación mostrados como código en la UI.
- `iniciar_servidor/1`: inicia el servidor HTTP.
- `puerto_servidor/1`: obtiene el puerto desde `PORT` o usa `8090`.

## Control de versiones

Repositorio remoto configurado:

```text
https://github.com/Tobdge/SISTEMA-EXPERTO-PROLOG.git
```
