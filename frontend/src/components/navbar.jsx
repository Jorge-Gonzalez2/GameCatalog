import '../styles/navbar.css';

function Navbar() {
    return (
        <nav className="navbar">
            <h2>GameCatalog</h2>

            <div className="nav-links">
                <a href="/">Inicio</a>
                <a href="/administracion">Administración</a>
                <a href="/login">Iniciar sesión</a>
            </div>
        </nav>
    );
}

export default Navbar;