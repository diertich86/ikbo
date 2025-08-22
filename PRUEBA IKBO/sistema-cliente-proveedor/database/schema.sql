CREATE DATABASE supplier_client_system;
\c supplier_client_system;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE TYPE user_role AS ENUM ('client', 'supplier');
CREATE TYPE request_status AS ENUM ('pending', 'quoted', 'accepted', 'counter_offered', 'rejected', 'closed');

-- Tabla de usuarios
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    role user_role NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    company_name VARCHAR(200),
    phone VARCHAR(20),
    address TEXT,
    is_active BOOLEAN DEFAULT true,
    email_verified BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabla de refresh tokens
CREATE TABLE refresh_tokens (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    token VARCHAR(500) NOT NULL,
    expires_at TIMESTAMP WITH TIME ZONE NOT NULL,
    is_revoked BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabla categorías de productos
CREATE TABLE product_categories (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name VARCHAR(100) NOT NULL,
    description TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Tabla solicitudes de productos
CREATE TABLE product_requests (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    category_id UUID REFERENCES product_categories(id),
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    quantity INTEGER NOT NULL DEFAULT 1,
    unit VARCHAR(50),
    budget_range_min DECIMAL(12,2),
    budget_range_max DECIMAL(12,2),
    delivery_date DATE,
    status request_status DEFAULT 'pending',
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT check_client_role CHECK (
        (SELECT role FROM users WHERE id = client_id) = 'client'
    )
);

-- Tabla ofertas/cotizaciones
CREATE TABLE quotes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    request_id UUID NOT NULL REFERENCES product_requests(id) ON DELETE CASCADE,
    supplier_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    price DECIMAL(12,2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'USD',
    delivery_time INTEGER, -- días
    terms_and_conditions TEXT,
    valid_until DATE,
    is_accepted BOOLEAN DEFAULT false,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT check_supplier_role CHECK (
        (SELECT role FROM users WHERE id = supplier_id) = 'supplier'
    ),
    UNIQUE(request_id, supplier_id) -- Un proveedor solo puede cotizar una vez por solicitud
);

-- Tabla de contraofertas
CREATE TABLE counter_offers (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    quote_id UUID NOT NULL REFERENCES quotes(id) ON DELETE CASCADE,
    client_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    counter_price DECIMAL(12,2) NOT NULL,
    counter_terms TEXT,
    message TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT check_client_role_counter CHECK (
        (SELECT role FROM users WHERE id = client_id) = 'client'
    )
);

-- Tabla de auditoría para cambios de estado
CREATE TABLE status_history (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    request_id UUID NOT NULL REFERENCES product_requests(id) ON DELETE CASCADE,
    old_status request_status,
    new_status request_status NOT NULL,
    changed_by UUID NOT NULL REFERENCES users(id),
    notes TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_refresh_tokens_user_id ON refresh_tokens(user_id);
CREATE INDEX idx_refresh_tokens_expires_at ON refresh_tokens(expires_at);
CREATE INDEX idx_product_requests_client_id ON product_requests(client_id);
CREATE INDEX idx_product_requests_status ON product_requests(status);
CREATE INDEX idx_quotes_request_id ON quotes(request_id);
CREATE INDEX idx_quotes_supplier_id ON quotes(supplier_id);
CREATE INDEX idx_counter_offers_quote_id ON counter_offers(quote_id);

-- Función para actualizar updated_at automáticamente
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users 
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_product_requests_updated_at BEFORE UPDATE ON product_requests 
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_quotes_updated_at BEFORE UPDATE ON quotes 
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Insertar categorías de productos por defecto
INSERT INTO product_categories (name, description) VALUES
    ('Electrónicos', 'Dispositivos y componentes electrónicos'),
    ('Textiles', 'Ropa, telas y productos textiles'),
    ('Alimentos', 'Productos alimenticios y bebidas'),
    ('Construcción', 'Materiales y herramientas de construcción'),
    ('Oficina', 'Suministros y equipos de oficina'),
    ('Industrial', 'Maquinaria y equipos industriales'),
    ('Servicios', 'Servicios profesionales y consultorías');

-- Insertar usuarios de prueba (contraseña: 123456)
INSERT INTO users (email, password_hash, role, first_name, last_name, company_name, is_active, email_verified) VALUES
    ('cliente1@test.com', '$2b$10$rOtUQbGkzGQQx6jBvXrz6.vMZFvN9xV8qz3KmHoV7wF6nK8dV9dD6', 'client', 'Juan', 'Pérez', 'Comercial Pérez S.A.', true, true),
    ('cliente2@test.com', '$2b$10$rOtUQbGkzGQQx6jBvXrz6.vMZFvN9xV8qz3KmHoV7wF6nK8dV9dD6', 'client', 'María', 'García', 'García Enterprises', true, true),
    ('proveedor1@test.com', '$2b$10$rOtUQbGkzGQQx6jBvXrz6.vMZFvN9xV8qz3KmHoV7wF6nK8dV9dD6', 'supplier', 'Carlos', 'López', 'Suministros López', true, true),
    ('proveedor2@test.com', '$2b$10$rOtUQbGkzGQQx6jBvXrz6.vMZFvN9xV8qz3KmHoV7wF6nK8dV9dD6', 'supplier', 'Ana', 'Martínez', 'Distribuidora Martínez', true, true);