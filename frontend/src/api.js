// Capa de acceso a la API Django REST. Maneja el token JWT.
export const API = 'http://127.0.0.1:8000/api';

const leer = (k) => localStorage.getItem(k);

export function guardarSesion(datos) {
    localStorage.setItem('access', datos.access);
    localStorage.setItem('refresh', datos.refresh);
    localStorage.setItem('username', datos.username);
    localStorage.setItem('is_staff', datos.is_staff ? '1' : '');
}

export function cerrarSesion() {
    ['access', 'refresh', 'username', 'is_staff'].forEach((k) => localStorage.removeItem(k));
}

export function obtenerSesion() {
    if (!leer('access')) return null;
    return { username: leer('username'), is_staff: !!leer('is_staff') };
}

async function renovarToken() {
    const refresh = leer('refresh');
    if (!refresh) return false;
    const r = await fetch(`${API}/auth/refresh/`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ refresh }),
    });
    if (!r.ok) return false;
    localStorage.setItem('access', (await r.json()).access);
    return true;
}

// fetch con cabecera Authorization; si el token venció (401) lo renueva y reintenta una vez.
export async function apiFetch(ruta, opciones = {}, reintento = true) {
    const headers = { ...(opciones.headers || {}) };
    const token = leer('access');
    if (token) headers.Authorization = `Bearer ${token}`;
    const r = await fetch(`${API}${ruta}`, { ...opciones, headers });
    if (r.status === 401 && token && reintento) {
        if (await renovarToken()) return apiFetch(ruta, opciones, false);
        cerrarSesion();
    }
    return r;
}

export async function apiJson(ruta, opciones) {
    const r = await apiFetch(ruta, opciones);
    const datos = r.status === 204 ? null : await r.json().catch(() => null);
    if (!r.ok) throw { status: r.status, errores: datos };
    return datos;
}

// Convierte {campo: ["error"]} en texto legible
export function textoErrores(e) {
    if (!e || !e.errores) return 'No se pudo conectar con el servidor.';
    if (e.errores.detail) return e.errores.detail;
    return Object.entries(e.errores)
        .map(([campo, msgs]) => `${campo}: ${[].concat(msgs).join(' ')}`)
        .join(' | ');
}
