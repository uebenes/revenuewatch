---
title: "Política de privacidad"
description: "Cómo tratan los datos RevenueWatch y este sitio web: sin backend propio, los datos de ingresos se quedan en tu dispositivo y publicidad solo en la versión gratuita."
---

## 1. Responsable del tratamiento

SmartDeer GmbH\
Liesel-Bach-Str. 30\
71034 Böblingen\
Alemania\
Correo electrónico: [info@smartdeer.org](mailto:info@smartdeer.org)

Esta política de privacidad se aplica a la app RevenueWatch para iOS y Android («la app») y a los sitios web revenuewatch.smartdeer.de y revenuewatch.smartdeer.org («el sitio web»).

## 2. Lo esencial en resumen

- RevenueWatch **no tiene backend propio**. Tus datos de ingresos de RevenueCat y AdMob se transfieren directamente entre tu dispositivo y el proveedor correspondiente y se almacenan solo en tu dispositivo. Nosotros no los recibimos.
- Tus credenciales (clave secreta de RevenueCat, inicio de sesión de Google) se guardan solo en el almacenamiento seguro de tu dispositivo.
- La **versión gratuita** muestra publicidad mediante Google AdMob. La publicidad personalizada y el seguimiento solo se producen con tu consentimiento. Con **Premium**, la app no carga ningún SDK publicitario.
- Gestionamos la compra de Premium a través de RevenueCat con un identificador anónimo.
- El sitio web no utiliza cookies ni seguimiento.

## 3. Tratamiento de datos en la app

### 3.1 Conexión con RevenueCat

Cuando conectas un proyecto de RevenueCat, introduces una clave secreta (solo lectura) y el ID del proyecto. La app los utiliza para obtener las métricas y transacciones de tu proyecto directamente a través de la API de RevenueCat. Los datos se transfieren exclusivamente a RevenueCat, Inc. Para este tratamiento, RevenueCat es tu contraparte contractual; se aplican las condiciones de tu cuenta de RevenueCat. Para la vista de clientes, la app también obtiene las suscripciones y los eventos de suscripción (p. ej., cancelación, vencimiento, problema de pago) de tus clientes de pago. Para ello trata el ID de cliente (`app_user_id`) que tu app asigna en RevenueCat; no se guardan direcciones de correo electrónico ni atributos de suscriptor. Cuando abres un cliente en la app, esta obtiene además cuándo abrió ese cliente tu app por última vez, en qué país, con qué versión de la app y en qué plataforma (con la versión del sistema). No se obtiene ninguna ubicación más precisa que el país.

Puedes conectar varios proyectos de RevenueCat, cada uno con su propia clave secreta. Cada clave se utiliza solo para las consultas de su proyecto. Si eliminas un proyecto, la app borra de tu dispositivo su clave, su icono y sus datos.

La app carga el icono de un proyecto desde la dirección de internet que RevenueCat indica para él, incluidas las posibles redirecciones (p. ej., a un servidor de Apple), y lo guarda en tu dispositivo. Por motivos técnicos, los operadores de estos servidores reciben tu dirección IP. No se transmiten claves secretas, datos de ingresos ni datos de clientes.

### 3.2 Conexión con AdMob

Cuando conectas una cuenta de AdMob, inicias sesión con Google y concedes a la app acceso de solo lectura (`admob.readonly`). La app lo utiliza para obtener los informes de tu cuenta de AdMob directamente a través de la API de AdMob. El inicio de sesión y todas las solicitudes se realizan exclusivamente entre tu dispositivo y Google. Puedes desconectar la cuenta en la app o revocar el acceso en tu cuenta de Google en cualquier momento.

### 3.3 Almacenamiento local

La app guarda métricas, informes, transacciones y ajustes en una base de datos de tu dispositivo para que estén disponibles sin conexión. Esto incluye un listado de clientes con el ID de cliente (`app_user_id`), las suscripciones y los eventos de suscripción de tus clientes de pago. De los clientes cuyo detalle hayas abierto, contiene también la fecha y hora, el país, la versión de la app y la plataforma (con la versión del sistema) de la última apertura de tu app. No sale del dispositivo; solo si eliges «Abrir en RevenueCat» en el detalle del cliente, tu navegador abre el panel de RevenueCat con el ID de cliente en la dirección. El listado de clientes se elimina al desconectar RevenueCat, con «Eliminar todos los datos locales» o al desinstalar la app. Las credenciales se guardan en el llavero de iOS o en el Android Keystore y se excluyen de las copias de seguridad del dispositivo. «Eliminar todos los datos locales» en los ajustes, o desinstalar la app, elimina todos estos datos. El bloqueo opcional de la app utiliza la biometría o el código de tu dispositivo; no recibimos ningún dato de ello.

La base jurídica para ofrecer estas funciones es la ejecución del contrato de uso (art. 6, apdo. 1, letra b del RGPD). Como los datos solo salen de tu dispositivo hacia el proveedor correspondiente, SmartDeer GmbH no trata ninguno de tus datos de ingresos ni de tus credenciales.

### 3.4 Publicidad en la versión gratuita (Google AdMob)

La versión gratuita muestra un banner publicitario. Para ello utilizamos el Google Mobile Ads SDK de Google Ireland Limited, Gordon House, Barrow Street, Dublín 4, Irlanda («Google»).

- **Consentimiento:** antes del primer anuncio, la app te pide tu consentimiento mediante la User Messaging Platform (UMP) de Google (en el EEE, el Reino Unido y Suiza). En iOS, la app pregunta además mediante App Tracking Transparency (ATT) si puede utilizarse el identificador publicitario (IDFA). Puedes cambiar tu elección en cualquier momento en los ajustes, en «Opciones de privacidad de anuncios», o en los ajustes de iOS.
- **Datos tratados:** dirección IP (y una ubicación aproximada derivada de ella), información del dispositivo y de la app, interacciones con los anuncios, datos de diagnóstico del SDK y, solo con tu consentimiento, el identificador publicitario de tu dispositivo (IDFA o ID de publicidad de Google).
- **Finalidades:** mostrar y medir anuncios, publicidad personalizada con consentimiento, prevención del fraude y del abuso.
- **Bases jurídicas:** tu consentimiento para acceder a información de tu dispositivo y para la publicidad personalizada (art. 25, apdo. 1 TDDDG, art. 6, apdo. 1, letra a del RGPD). Sin consentimiento, Google puede mostrar anuncios no personalizados o limitados; el tratamiento técnicamente necesario para ello se basa en nuestro interés legítimo en financiar la versión gratuita mediante publicidad (art. 6, apdo. 1, letra f del RGPD).
- Tus datos de ingresos, credenciales o los identificadores de tus propias cuentas de RevenueCat y AdMob **no** se transmiten al sistema publicitario.

Google trata parte de los datos bajo su propia responsabilidad. Más información: [policies.google.com/privacy](https://policies.google.com/privacy) y [policies.google.com/technologies/partner-sites](https://policies.google.com/technologies/partner-sites).

### 3.5 Compra de Premium (RevenueCat)

Premium es una compra única a través del App Store o Google Play. Para gestionar la compra utilizamos RevenueCat, Inc., 1032 E Brandon Blvd #3003, Brandon, FL 33511, EE. UU., en un proyecto propio e independiente de tu proyecto de RevenueCat. Se tratan un ID de usuario de la app aleatorio y anónimo, los recibos de compra de la tienda y datos técnicos como la versión de la app, el sistema operativo y el país de la tienda. No recibimos tu nombre ni tu dirección de correo electrónico. El pago lo gestionan Apple o Google. La base jurídica es la ejecución del contrato (art. 6, apdo. 1, letra b del RGPD). RevenueCat actúa como nuestro encargado del tratamiento.

### 3.6 Comentarios

Si eliges «Enviar comentarios» en la app, se abre tu app de correo con un mensaje preparado que contiene la versión de la app, la plataforma y el idioma. Solo recibimos lo que realmente envías y lo utilizamos para atender tu solicitud (art. 6, apdo. 1, letra f del RGPD). Eliminamos los correos una vez atendidos, salvo que existan obligaciones de conservación.

## 4. Sitio web

El sitio web está alojado por IONOS SE, Elgendorfer Str. 57, 56410 Montabaur, Alemania. Cada vez que se solicita una página, el servidor web trata automáticamente datos de conexión: dirección IP, fecha y hora, dirección solicitada, cantidad de datos transferidos, código de estado, referente e identificador del navegador. Esto es necesario para ofrecer el sitio web y mantenerlo seguro (art. 6, apdo. 1, letra f del RGPD). IONOS elimina o anonimiza automáticamente estos registros al cabo de poco tiempo. IONOS actúa como nuestro encargado del tratamiento.

El sitio web no utiliza cookies, servicios de análisis ni de seguimiento y no carga contenidos de terceros. Las fuentes se sirven desde nuestro propio servidor.

## 5. Transferencias a terceros países

Google y RevenueCat pueden transferir datos a EE. UU. La base es el EU-U.S. Data Privacy Framework cuando el proveedor correspondiente está certificado y, en caso contrario, las cláusulas contractuales tipo de la Comisión Europea (art. 46, apdo. 2, letra c del RGPD).

## 6. Plazos de conservación

- Datos en la app: hasta que desconectes la fuente, elimines los datos en los ajustes o desinstales la app.
- Compra de Premium: mientras la compra sea válida y existan obligaciones legales de conservación.
- Publicidad: según los plazos de Google; puedes retirar tu consentimiento en cualquier momento.
- Registros del servidor del sitio web: unos pocos días en IONOS.

## 7. Tus derechos

Tienes derecho de acceso (art. 15 del RGPD), rectificación (art. 16 del RGPD), supresión (art. 17 del RGPD), limitación del tratamiento (art. 18 del RGPD) y portabilidad de los datos (art. 20 del RGPD). Puedes retirar tu consentimiento en cualquier momento con efecto para el futuro (art. 7, apdo. 3 del RGPD); en la app, mediante «Opciones de privacidad de anuncios».

Cuando tratamos datos sobre la base de intereses legítimos (art. 6, apdo. 1, letra f del RGPD), puedes oponerte en cualquier momento por motivos relacionados con tu situación particular (art. 21 del RGPD).

Para ejercer tus derechos basta con enviar un correo a [info@smartdeer.org](mailto:info@smartdeer.org). Como no recibimos los datos de tu app, no podemos informarte sobre ellos; puedes consultarlos y eliminarlos tú mismo en la app en cualquier momento.

También tienes derecho a presentar una reclamación ante una autoridad de control de protección de datos, por ejemplo el Comisionado de Protección de Datos y Libertad de Información de Baden-Württemberg.

No se toman decisiones automatizadas en el sentido del art. 22 del RGPD. La app no está dirigida a menores de 16 años.

## 8. Cambios

Actualizamos esta política de privacidad cuando cambian la app, el sitio web o la situación jurídica. Se aplica la versión publicada aquí.
