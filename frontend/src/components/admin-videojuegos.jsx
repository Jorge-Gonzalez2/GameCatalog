import { useEffect, useState } from 'react';
import '../styles/formularios.css';
import { apiJson, textoErrores } from '../api';
import { reglaDisponibilidad } from '../utils';

const VACIO = {
    nombre: '', descripcion: '', disponibilidad: '',
    dispositivos: [], distribuciones: [], servicios: [],
};

function AdminVideojuegos() {
    const [juegos, setJuegos] = useState([]);
    const [plat, setPlat] = useState(null); // árbol /plataformas/
    const [form, setForm] = useState(VACIO);
    const [imagen, setImagen] = useState(null);
    const [editandoId, setEditandoId] = useState(null);
    const [error, setError] = useState('');
    const [mensaje, setMensaje] = useState('');

    const cargar = () =>
        Promise.all([apiJson('/videojuegos/'), apiJson('/plataformas/')])
            .then(([j, p]) => { setJuegos(j); setPlat(p); })
            .catch((e) => setError(textoErrores(e)));

    useEffect(() => { cargar(); }, []);

    const cambiar = (e) => setForm({ ...form, [e.target.name]: e.target.value });

    const alternar = (campo, id) => {
        const lista = form[campo];
        setForm({ ...form, [campo]: lista.includes(id) ? lista.filter((x) => x !== id) : [...lista, id] });
    };

    const limpiar = () => { setForm(VACIO); setImagen(null); setEditandoId(null); };

    const guardar = async (e) => {
        e.preventDefault();
        setError(''); setMensaje('');
        // multipart/form-data porque lleva una imagen
        const datos = new FormData();
        datos.append('nombre', form.nombre);
        datos.append('descripcion', form.descripcion);
        datos.append('disponibilidad', form.disponibilidad);
        form.dispositivos.forEach((id) => datos.append('dispositivos', id));
        form.distribuciones.forEach((id) => datos.append('distribuciones', id));
        form.servicios.forEach((id) => datos.append('servicios', id));
        if (imagen) datos.append('imagen', imagen);

        try {
            // PUT al editar (reemplazo completo), POST al crear
            await apiJson(editandoId ? `/videojuegos/${editandoId}/` : '/videojuegos/', {
                method: editandoId ? 'PUT' : 'POST',
                body: datos,
            });
            setMensaje(editandoId ? 'Videojuego actualizado.' : 'Videojuego creado.');
            limpiar();
            cargar();
        } catch (err) {
            setError(textoErrores(err));
        }
    };

    const editar = (j) => {
        setEditandoId(j.id);
        setImagen(null);
        setForm({
            nombre: j.nombre, descripcion: j.descripcion, disponibilidad: j.disponibilidad,
            dispositivos: j.dispositivos, distribuciones: j.distribuciones, servicios: j.servicios,
        });
        window.scrollTo({ top: 0, behavior: 'smooth' });
    };

    const eliminar = async (j) => {
        if (!window.confirm(`¿Eliminar "${j.nombre}"?`)) return;
        setError(''); setMensaje('');
        try {
            await apiJson(`/videojuegos/${j.id}/`, { method: 'DELETE' });
            setMensaje('Videojuego eliminado.');
            cargar();
        } catch (err) {
            setError(textoErrores(err));
        }
    };

    const checks = (campo, grupos) => (
        <div>
            {grupos.map((g) => (
                <div key={g.clave} className="subgrupo">
                    <small>{g.etiqueta}</small>
                    <div className="checks">
                        {g.items.map((x) => (
                            <label key={x.id} className="check">
                                <input type="checkbox" checked={form[campo].includes(x.id)} onChange={() => alternar(campo, x.id)} />
                                {x.nombre}
                            </label>
                        ))}
                    </div>
                </div>
            ))}
        </div>
    );

    const dispSel = plat?.disponibilidades.find((d) => d.id === Number(form.disponibilidad));

    return (
        <>
            <form onSubmit={guardar} className="formulario-caja ancho">
                <h2>{editandoId ? 'Editar videojuego' : 'Nuevo videojuego'}</h2>

                <label>Nombre</label>
                <input type="text" name="nombre" value={form.nombre} onChange={cambiar} required />

                <label>Descripción</label>
                <textarea name="descripcion" value={form.descripcion} onChange={cambiar} required rows={3} />

                <label>Imagen {editandoId && '(déjala vacía para mantener la actual)'}</label>
                <input type="file" accept="image/*" onChange={(e) => setImagen(e.target.files[0])} required={!editandoId} />

                <label>Disponibilidad</label>
                <select name="disponibilidad" value={form.disponibilidad} onChange={cambiar} required>
                    <option value="">Selecciona...</option>
                    {plat?.disponibilidades.map((d) => <option key={d.id} value={d.id}>{d.nombre}</option>)}
                </select>
                {dispSel && <p className="ayuda">Regla: {reglaDisponibilidad(dispSel.nombre)}</p>}

                <label>Dispositivos</label>
                {plat && checks('dispositivos', plat.dispositivos)}
                <label>Distribución digital</label>
                {plat && checks('distribuciones', plat.distribuciones)}
                <label>Servicios y nube</label>
                {plat && checks('servicios', plat.servicios)}

                {error && <p className="mensaje-error">{error}</p>}
                {mensaje && <p className="mensaje-ok">{mensaje}</p>}

                <div className="fila-botones">
                    <button type="submit" className="boton">{editandoId ? 'Guardar cambios' : 'Crear'}</button>
                    {editandoId && <button type="button" className="boton secundario" onClick={limpiar}>Cancelar</button>}
                </div>
            </form>

            <table className="tabla">
                <thead>
                    <tr><th>Imagen</th><th>Nombre</th><th>Disponibilidad</th><th>Acciones</th></tr>
                </thead>
                <tbody>
                    {juegos.map((j) => (
                        <tr key={j.id}>
                            <td><img src={j.imagen} alt={j.nombre} width="70" /></td>
                            <td>{j.nombre}</td>
                            <td>{j.disponibilidad_detalle?.nombre}</td>
                            <td className="acciones">
                                <button onClick={() => editar(j)}>Editar</button>
                                <button className="peligro" onClick={() => eliminar(j)}>Eliminar</button>
                            </td>
                        </tr>
                    ))}
                </tbody>
            </table>
        </>
    );
}

export default AdminVideojuegos;
