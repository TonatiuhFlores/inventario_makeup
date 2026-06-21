# Especificación de Casos de Uso

## Sistema de Inventario de Productos Cosméticos

---

# CU-01: Agregar Producto

## Descripción

Permite registrar un nuevo producto cosmético dentro del inventario.

## Precondiciones

* La aplicación debe estar en ejecución.
* El usuario debe encontrarse en el menú principal.

## Postcondiciones

* El producto queda almacenado en la base de datos local.
* El inventario se actualiza automáticamente.

## Flujo Principal (Ideal)

1. El usuario selecciona la opción **Agregar Producto**.
2. El sistema muestra el formulario de captura.
3. El usuario introduce:

   * Nombre del producto.
   * Marca.
   * Precio de compra.
   * Precio de venta.
   * Cantidad disponible.
4. El usuario selecciona **Guardar**.
5. El sistema valida la información.
6. El sistema registra el producto.
7. El sistema muestra un mensaje de éxito.

## Flujo Alternativo

### A1: Campos vacíos

1. El usuario deja uno o más campos vacíos.
2. El sistema muestra un mensaje de error.
3. El sistema solicita completar la información.

### A2: Cantidad negativa

1. El usuario introduce una cantidad menor a cero.
2. El sistema rechaza el registro.
3. El sistema muestra un mensaje indicando el error.

## Reglas de Negocio

* RN-01: El nombre del producto es obligatorio.
* RN-02: El precio de compra debe ser mayor a cero.
* RN-03: El precio de venta debe ser mayor a cero.
* RN-04: La existencia inicial no puede ser negativa.
* RN-05: No deben existir productos duplicados con el mismo nombre y marca.

---

# CU-02: Consultar Inventario

## Descripción

Permite visualizar todos los productos registrados.

## Precondiciones

* Debe existir al menos un producto registrado.

## Postcondiciones

* Se muestra el listado actualizado de productos.

## Flujo Principal

1. El usuario selecciona **Inventario**.
2. El sistema recupera los productos almacenados.
3. El sistema muestra la lista.

## Flujo Alternativo

### A1: Inventario vacío

1. El sistema detecta que no existen productos.
2. Muestra un mensaje informativo.

## Reglas de Negocio

* RN-06: Los productos deben mostrarse ordenados alfabéticamente.
* RN-07: Debe visualizarse el stock actual de cada producto.

---

# CU-03: Buscar Producto

## Descripción

Permite localizar un producto específico dentro del inventario.

## Precondiciones

* Deben existir productos registrados.

## Postcondiciones

* Se muestran únicamente los productos coincidentes.

## Flujo Principal

1. El usuario accede al inventario.
2. Introduce un criterio de búsqueda.
3. El sistema filtra los registros.
4. Muestra los resultados encontrados.

## Flujo Alternativo

### A1: Sin coincidencias

1. El sistema no encuentra productos.
2. Muestra el mensaje **"No se encontraron resultados"**.

## Reglas de Negocio

* RN-08: La búsqueda debe permitir coincidencias parciales.
* RN-09: La búsqueda no distinguirá entre mayúsculas y minúsculas.

---

# CU-04: Editar Producto

## Descripción

Permite modificar la información de un producto existente.

## Precondiciones

* El producto debe existir.

## Postcondiciones

* La información queda actualizada en el inventario.

## Flujo Principal

1. El usuario selecciona un producto.
2. Presiona **Editar**.
3. Modifica los datos necesarios.
4. Presiona **Guardar**.
5. El sistema actualiza la información.

## Flujo Alternativo

### A1: Datos inválidos

1. El usuario introduce valores incorrectos.
2. El sistema rechaza la modificación.
3. Solicita corrección.

## Reglas de Negocio

* RN-10: El stock nunca podrá ser negativo.
* RN-11: El precio de venta debe ser mayor que cero.
* RN-12: El nombre del producto no puede quedar vacío.

---

# CU-05: Eliminar Producto

## Descripción

Permite eliminar un producto del inventario.

## Precondiciones

* El producto debe existir.

## Postcondiciones

* El producto es eliminado del inventario.

## Flujo Principal

1. El usuario selecciona un producto.
2. Presiona **Eliminar**.
3. El sistema solicita confirmación.
4. El usuario confirma.
5. El sistema elimina el registro.

## Flujo Alternativo

### A1: Cancelación

1. El usuario cancela la operación.
2. El sistema conserva el producto.

## Reglas de Negocio

* RN-13: Toda eliminación debe requerir confirmación.
* RN-14: Los datos eliminados no podrán recuperarse.

---

# CU-06: Registrar Venta

## Descripción

Permite registrar la venta de uno o varios productos.

## Precondiciones

* El producto debe existir.
* Debe haber inventario disponible.

## Postcondiciones

* La venta queda registrada.
* El stock disminuye automáticamente.

## Flujo Principal

1. El usuario selecciona **Registrar Venta**.
2. Selecciona un producto.
3. Introduce la cantidad vendida.
4. El sistema verifica existencias.
5. El sistema descuenta el stock.
6. El sistema registra la venta.
7. El sistema muestra un mensaje de éxito.

## Flujo Alternativo

### A1: Stock insuficiente

1. El usuario intenta vender más unidades de las disponibles.
2. El sistema rechaza la operación.
3. Muestra un mensaje de advertencia.

### A2: Cantidad inválida

1. El usuario introduce cero o números negativos.
2. El sistema impide el registro.

## Reglas de Negocio

* RN-15: No se pueden registrar ventas con cantidad igual a cero.
* RN-16: No se pueden registrar ventas con cantidades negativas.
* RN-17: El sistema no permitirá vender más unidades de las disponibles.
* RN-18: Cada venta debe actualizar el inventario automáticamente.

---

# CU-07: Visualizar Productos con Bajo Stock

## Descripción

Permite identificar productos que están por agotarse.

## Precondiciones

* Deben existir productos registrados.

## Postcondiciones

* Los productos críticos quedan identificados visualmente.

## Flujo Principal

1. El usuario consulta el inventario.
2. El sistema verifica las existencias.
3. Resalta los productos con bajo stock.

## Flujo Alternativo

### A1: No existen productos con bajo stock

1. El sistema verifica el inventario.
2. No encuentra productos críticos.
3. Muestra estado normal.

## Reglas de Negocio

* RN-19: Un producto tendrá stock bajo cuando tenga 3 unidades o menos.
* RN-20: Un producto agotado tendrá stock igual a 0.
* RN-21: Los productos agotados deberán mostrarse en color rojo.

---

# CU-08: Visualizar Dashboard

## Descripción

Permite consultar información general del negocio.

## Precondiciones

* La aplicación debe contener información registrada.

## Postcondiciones

* Se muestran indicadores actualizados.

## Flujo Principal

1. El usuario accede al panel principal.
2. El sistema calcula:

   * Total de productos.
   * Productos agotados.
   * Productos con bajo stock.
   * Ventas realizadas.
3. El sistema presenta la información.

## Flujo Alternativo

### A1: Sin datos registrados

1. El sistema detecta que no existen registros.
2. Muestra indicadores en cero.

## Reglas de Negocio

* RN-22: Los indicadores deben actualizarse en tiempo real.
* RN-23: Los datos mostrados deben corresponder al estado actual del inventario.

---

# CU-09: Generar Reporte PDF

## Descripción

Permite exportar el inventario a un archivo PDF.

## Precondiciones

* Debe existir información registrada.

## Postcondiciones

* Se genera un archivo PDF con el inventario.

## Flujo Principal

1. El usuario selecciona **Generar Reporte**.
2. El sistema recopila los datos.
3. Genera el documento PDF.
4. Guarda el archivo.
5. Informa al usuario que el proceso fue exitoso.

## Flujo Alternativo

### A1: Inventario vacío

1. El sistema detecta que no existen productos.
2. Cancela la generación del reporte.
3. Muestra un mensaje informativo.

## Reglas de Negocio

* RN-24: El reporte debe incluir fecha y hora de generación.
* RN-25: El reporte debe contener todos los productos registrados.
* RN-26: El reporte debe mostrar existencias y precios de venta.

---

# Reglas de Negocio Generales del Sistema

* RNG-01: Todos los productos deben tener un identificador único.
* RNG-02: Ningún producto puede tener cantidades negativas.
* RNG-03: Ningún precio puede ser menor o igual a cero.
* RNG-04: El sistema debe conservar la información aunque se cierre la aplicación.
* RNG-05: Todas las ventas deben afectar inmediatamente el inventario.
* RNG-06: El inventario debe actualizarse automáticamente después de cualquier operación.
* RNG-07: La aplicación debe funcionar sin conexión a internet.
* RNG-08: La información se almacenará localmente en el dispositivo Android.
* RNG-09: La información deberá mostrarse de forma clara y comprensible para el usuario.
* RNG-10: El sistema deberá responder a las operaciones en un tiempo menor a 3 segundos.
