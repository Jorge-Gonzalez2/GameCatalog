import { useState } from 'react';
import '../styles/formularios.css';
import { API, guardarSesion, textoErrores } from '../api';

function Login({ alIniciarSesion }) {
    const [modoRegistro, setModoRegistro] = useState(false);
    const [form, setForm] = useState({ username: '', email: '', password: '' });
    const [mensaje, setMensaje] = useState('');
    const [error, setError] = useState('');

    const cambiar = (e) => setForm({ ...form, [e.target.name]: e.target.value });

    const post = async (ruta, cuerpo) => {
        const r = await fetch(`${API}${ruta}`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(cuerpo),
        });
        const datos = await r.json().catch(() => null);
        if (!r.ok) throw { status: r.status, errores: datos };
        return datos;
    };

    const enviar = async (e) => {
        e.preventDefault();
        setError('');
        setMensaje('');
        try {
            if (modoRegistro) {
                await post('/auth/registro/', form);
                setMensaje('Cuenta de cliente creada. Ahora puedes iniciar sesión.');
                setModoRegistro(false);
            } else {
                const datos = await post('/auth/login/', {
                    username: form.username,
                    password: form.password,
                });
                guardarSesion(datos);
                alIniciarSesion();
            }
        } catch (err) {
            setError(err.status === 401 ? 'Usuario o contraseña incorrectos.' : textoErrores(err));
        }
    };

    return (
        <main className="formulario-caja">
            <h1>{modoRegistro ? 'Crear cuenta' : 'Iniciar sesión'}</h1>
            <form onSubmit={enviar}>
                <label>Usuario</label>
                <input name="username" value={form.username} onChange={cambiar} required />

                {modoRegistro && (
                    <>
                        <label>Correo</label>
                        <input type="email" name="email" value={form.email} onChange={cambiar} />
                    </>
                )}

                <label>Contraseña</label>
                <input type="password" name="password" value={form.password} onChange={cambiar} required />

                {error && <p className="mensaje-error">{error}</p>}
                {mensaje && <p className="mensaje-ok">{mensaje}</p>}

                <button type="submit" className="boton">{modoRegistro ? 'Registrarme' : 'Entrar'}</button>
            </form>
            <p className="cambiar-modo" onClick={() => { setModoRegistro(!modoRegistro); setError(''); }}>
                {modoRegistro ? '¿Ya tienes cuenta? Inicia sesión' : '¿No tienes cuenta? Regístrate'}
            </p>
        </main>
    );
}

export default Login;
