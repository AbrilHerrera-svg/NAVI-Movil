# Flujo de trabajo del equipo

Somos 4 personas trabajando en este repo: Abril, Nikte, Aldimer y Elias. Para no pisarnos el trabajo y mantener `main` siempre estable, seguimos este flujo.

## Regla de oro

**Nadie trabaja directo en `main`.** `main` siempre debe compilar y verse bien, porque es lo que se clona para revisar/entregar el proyecto.

## 1. Crear tu rama

Antes de empezar algo nuevo, actualiza tu `main` local y crea una rama a partir de ahí:

```powershell
git checkout main
git pull origin main
git checkout -b feature/nombre-de-lo-que-haces
```

Convención de nombres:
- `feature/...` para algo nuevo (ej. `feature/pantalla-pedidos`)
- `fix/...` para arreglar un bug (ej. `fix/carrito-bug`)

## 2. Trabajar y commitear

Commits frecuentes, no uno solo gigante al final. Mensajes que describan el cambio:

```powershell
git add .
git commit -m "feat(pedidos): agrega pantalla de historial de pedidos"
```

## 3. Subir la rama

```powershell
git push -u origin feature/nombre-de-lo-que-haces
```

(Solo necesitas `-u` la primera vez que subes esa rama; después basta con `git push`.)

## 4. Abrir un Pull Request

En GitHub, al hacer push va a aparecer un botón "Compare & pull request". Lo abres hacia `main`, describes brevemente qué hiciste, y lo dejas listo para revisión.

## 5. Revisión y merge

Idealmente otro integrante del equipo le echa un ojo al PR antes de mergear. Si no hay nadie más libre, se puede mergear uno mismo, pero siempre desde GitHub ("Merge pull request"), nunca pusheando directo a `main`.

Después de mergear, borra la rama (GitHub lo sugiere automáticamente).

## 6. Actualizar tu main local

Después de cualquier merge a `main`, antes de seguir trabajando:

```powershell
git checkout main
git pull origin main
```

## Acceso al repo

Si no puedes hacer `git push`, es porque te falta ser colaborador del repo en GitHub (Settings → Collaborators, lo agrega Abril).
