// Clase de color según el tipo de disponibilidad (colores del diagrama del Anexo 1)
export function claseDisponibilidad(nombre = '') {
    const n = nombre.toLowerCase();
    if (n.includes('total')) return 'disp-total';
    if (n.includes('consola')) return 'disp-consola';
    return 'disp-multi';
}

// Reglas de cada tipo (se muestran como ayuda en el formulario de administración)
export function reglaDisponibilidad(nombre = '') {
    const n = nombre.toLowerCase();
    if (n.includes('total')) return 'Exactamente 1 dispositivo.';
    if (n.includes('consola')) return 'Consolas de una sola marca (y opcionalmente PC).';
    if (n.includes('multi')) return 'Al menos 3 dispositivos.';
    return '';
}
