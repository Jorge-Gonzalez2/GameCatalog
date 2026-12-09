import { useEffect, useState } from 'react';
import '../styles/formularios.css';
import { apiJson, textoErrores } from '../api';

// CRUD genérico para las tablas simples (dispositivos, tiendas, servicios, disponibilidades)
function AdminCatalogo({ config }) {
    const vacio = Object.fromEntries(config.campos.map((c) => [c.name, '']));
    const [items, setItems] = useState([]);
    const [form, setForm] = useState(vacio);
    const [editandoId, setEditandoId] = useState(null);
    const [error, setError] = useState('');
    const [mensaje, setMensaje] = useState('');

    const cargar = () =>
        apiJson(config.ruta).then(setItems).catch((e) => setError(textoErrores(e)));

    useEffect(() => { cargar(); }, []); // eslint-disable-line react-hooks/exhaustive-deps

    const cambiar = (e) => setForm({ ...form, [e.target.name]: e.target.value });
    const limpiar = () => { setForm(vacio); setEditandoId(null); };

    const guardar = async (e) => {
        e.preventDefault();
        setError(''); setMensaje('');
        try {
            // POST para crear, PATCH para modificar parcialmente
            await apiJson(editandoId ? `${config.ruta}${editandoId}/` : config.ruta, {
                method: editandoId ? 'PATCH' : 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify(form),
            });
            setMensaje(editandoId ? 'Actualizado.' : 'Creado.');
            limpiar();
            cargar();
        } catch (err) {
            setError(textoErrores(err));
        }
    };

    const editar = (item) => {
        setEditandoId(item.id);
        setForm(Object.fromEntries(config.campos.map((c) => [c.name, item[c.name] ?? ''])));
    };

    const eliminar = async (item) => {
        if (!window.confirm(`¿Eliminar "${item.nombre}"?`)) return;
        setError(''); setMensaje('');
        try {
            await apiJson(`${config.ruta}${item.id}/`, { method: 'DELETE' });
            setMensaje('Eliminado.');
            cargar();
        } catch (err) {
            setError(textoErrores(err));
        }
    };

    const etiqueta = (campo, valor) =>
        campo.tipo === 'select' ? (campo.opciones.find((o) => o[0] === valor)?.[1] ?? valor) : valor;

    return (
        <>
            <form onSubmit={guardar} className="formulario-caja ancho">
                <h2>{editandoId ? `Editar en ${config.titulo}` : `Nuevo en ${config.titulo}`}</h2>

                {config.campos.map((c) => (
                    <div key={c.name}>
                        <label>{c.label}</label>
                        {c.tipo === 'select' ? (
                            <select name={c.name} value={form[c.name]} onChange={cambiar} required>
                                <option value="">Selecciona...</option>
                                {c.opciones.map(([v, t]) => <option key={v} value={v}>{t}</option>)}
                            </select>
                        ) : c.tipo === 'textarea' ? (
                            <textarea name={c.name} value={form[c.name]} onChange={cambiar} rows={3} required />
                        ) : (
                            <input type="text" name={c.name} value={form[c.name]} onChange={cambiar} required={!c.opcional} />
                        )}
                    </div>
                ))}

                {error && <p className="mensaje-error">{error}</p>}
                {mensaje && <p className="mensaje-ok">{mensaje}</p>}

                <div className="fila-botones">
                    <button type="submit" className="boton">{editandoId ? 'Guardar cambios' : 'Crear'}</button>
                    {editandoId && <button type="button" className="boton secundario" onClick={limpiar}>Cancelar</button>}
                </div>
            </form>

            <table className="tabla">
                <thead>
                    <tr>{config.campos.map((c) => <th key={c.name}>{c.label.split(' (')[0]}</th>)}<th>Acciones</th></tr>
                </thead>
                <tbody>
                    {items.map((item) => (
                        <tr key={item.id}>
                            {config.campos.map((c) => <td key={c.name}>{etiqueta(c, item[c.name])}</td>)}
                            <td className="acciones">
                                <button onClick={() => editar(item)}>Editar</button>
                                <button className="peligro" onClick={() => eliminar(item)}>Eliminar</button>
                            </td>
                        </tr>
                    ))}
                </tbody>
            </table>
        </>
    );
}

export default AdminCatalogo;
