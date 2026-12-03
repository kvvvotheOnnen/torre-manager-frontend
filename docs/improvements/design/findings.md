# Hallazgos seleccionados — rediseño del wizard de creación de proyecto

> Revisión de UI/UX del wizard de creación de proyecto (`torre_manager_frontend`),
> usando el wizard de registro de residente como referencia visual. El plan
> integrado vive en `plans/rediseno-creacion-proyecto.md`.

**1. Add haptic feedback to key moments**

The app feels flat when taps and results happen in silence. A subtle haptic vibration on a tab switch, a successful submit or an error makes the app feel responsive in the hand.

- **Link:** https://flutterpro.design/details/md/haptic-feedback

**2. Dismiss the keyboard when the user scrolls**

The user finishes typing and scrolls to see the rest, but the keyboard stays covering half the screen. Scrolling means they're done with the field, so close it for them.

- **Link:** https://flutterpro.design/details/md/dismiss-keyboard-on-scroll

**3. Update the browser tab title per page**

The tab title shows in the browser tab, history and bookmarks, and when it's the same on every page, a user with several tabs open can't tell them apart. Each page should say what it is.

- **Link:** https://flutterpro.design/details/md/browser-tab-title

**4. Unfocus the text field before opening a modal**

Opening a modal while a text field is focused brings the keyboard back when the modal closes, even though the user was done typing. Unfocus before opening and it stays away.

- **Link:** https://flutterpro.design/details/md/unfocus-before-modal

**5. Give every text field the right keyboard action**

Users should be able to fill a form and submit it with the keyboard's action key alone: it moves them to the next field, and on the last one, submits. No tapping each field by hand.

- **Link:** https://flutterpro.design/details/md/text-input-action

## Petición adicional: rediseño visual completo

El wizard de creación de proyecto debe verse como el wizard de registro de residente: fondo de la app, encabezado de marca, mapa de pasos, tarjeta glass para el contenido, tipografía y espaciados compartidos, y una barra de navegación integrada al contenido. No debe cambiar ninguna validación, estado, llamada al backend ni lógica de pasos.

- **Origen:** petición directa del desarrollador (no es una regla del catálogo).
- **Plan:** `plans/rediseno-creacion-proyecto.md`.
