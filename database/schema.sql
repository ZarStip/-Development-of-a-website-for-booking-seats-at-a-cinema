CREATE TABLE show_formats (
    id   SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE seat_types (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    coefficient NUMERIC(3,2) NOT NULL CHECK (coefficient > 0)
);
CREATE TABLE genres (
    id   SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE positions (
    id   SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE age_limits (
    id   SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE order_statuses (
    id   SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE statuses (
    id   SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE reaction_types (
    id   SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE users (
    id            SERIAL PRIMARY KEY,
    login         VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    email         VARCHAR(100) NOT NULL,
    phone         VARCHAR(100) NOT NULL UNIQUE,
    last_name     VARCHAR(100) NOT NULL,
    first_name    VARCHAR(100) NOT NULL,
    middle_name   VARCHAR(100),
    photo_url     VARCHAR(255)
);
CREATE UNIQUE INDEX ux_users_email_lower ON users (LOWER(email));
CREATE TABLE clients (
    id      SERIAL PRIMARY KEY,
    user_id INT NOT NULL UNIQUE REFERENCES users (id)
);
CREATE TABLE employees (
    id          SERIAL PRIMARY KEY,
    user_id     INT NOT NULL UNIQUE REFERENCES users (id),
    position_id INT NOT NULL REFERENCES positions (id)
);
CREATE TABLE halls (
    id            SERIAL PRIMARY KEY,
    hall_number   INT NOT NULL UNIQUE,
    layout_config VARCHAR(255) NOT NULL
);
CREATE TABLE hall_show_formats (
    hall_id        INT NOT NULL REFERENCES halls (id) ON DELETE CASCADE,
    show_format_id INT NOT NULL REFERENCES show_formats (id) ON DELETE CASCADE,
    PRIMARY KEY (hall_id, show_format_id)
);
CREATE TABLE seats (
    id           SERIAL PRIMARY KEY,
    hall_id      INT NOT NULL REFERENCES halls (id) ON DELETE CASCADE,
    seat_type_id INT NOT NULL REFERENCES seat_types (id),
    row_num      INT NOT NULL,
    seat_num     INT NOT NULL,
    UNIQUE (hall_id, row_num, seat_num)
);
CREATE TABLE films (
    id            SERIAL PRIMARY KEY,
    age_limit_id  INT NOT NULL REFERENCES age_limits (id),
    title         VARCHAR(100) NOT NULL,
    description   TEXT NOT NULL,
    critic_rating NUMERIC(3,1) NOT NULL CHECK (critic_rating BETWEEN 0 AND 10),
    review_rating NUMERIC(3,1) NOT NULL DEFAULT 0 CHECK (review_rating BETWEEN 0 AND 10),
    trailer_url   VARCHAR(255) NOT NULL,
    duration_min  INT NOT NULL CHECK (duration_min > 0),
    release_year  INT NOT NULL CHECK (release_year BETWEEN 1888 AND 2100),
    banner_url    VARCHAR(255) NOT NULL
);
CREATE TABLE directors (
    id          SERIAL PRIMARY KEY,
    last_name   VARCHAR(100) NOT NULL,
    first_name  VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    description TEXT NOT NULL,
    photo_url   VARCHAR(255)
);
CREATE TABLE actors (
    id          SERIAL PRIMARY KEY,
    last_name   VARCHAR(100) NOT NULL,
    first_name  VARCHAR(100) NOT NULL,
    middle_name VARCHAR(100),
    description TEXT NOT NULL,
    photo_url   VARCHAR(255)
);
CREATE TABLE film_genres (
    genre_id INT NOT NULL REFERENCES genres (id) ON DELETE CASCADE,
    film_id  INT NOT NULL REFERENCES films (id) ON DELETE CASCADE,
    PRIMARY KEY (genre_id, film_id)
);
CREATE TABLE film_actors (
    actor_id  INT NOT NULL REFERENCES actors (id) ON DELETE CASCADE,
    film_id   INT NOT NULL REFERENCES films (id) ON DELETE CASCADE,
    role_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (actor_id, film_id)
);
CREATE TABLE film_directors (
    director_id INT NOT NULL REFERENCES directors (id) ON DELETE CASCADE,
    film_id     INT NOT NULL REFERENCES films (id) ON DELETE CASCADE,
    PRIMARY KEY (director_id, film_id)
);
CREATE TABLE screenings (
    id             SERIAL PRIMARY KEY,
    film_id        INT NOT NULL REFERENCES films (id),
    hall_id        INT NOT NULL,
    show_format_id INT NOT NULL,
    start_time     TIMESTAMP NOT NULL,
    end_time       TIMESTAMP NOT NULL,
    price          NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    CHECK (end_time > start_time),
    FOREIGN KEY (hall_id, show_format_id) REFERENCES hall_show_formats (hall_id, show_format_id)
);
CREATE TABLE orders (
    id                 SERIAL PRIMARY KEY,
    client_id          INT NOT NULL REFERENCES clients (id),
    status_id          INT NOT NULL REFERENCES statuses (id)
    booking_expires_at TIMESTAMP,
    created_at         TIMESTAMP NOT NULL,
    total_amount       NUMERIC(10,2) NOT NULL CHECK (total_amount >= 0),
);
CREATE TABLE tickets (
    id           SERIAL PRIMARY KEY,
    order_id     INT NOT NULL REFERENCES orders (id),
    screening_id INT NOT NULL REFERENCES screenings (id),
    seat_id      INT NOT NULL REFERENCES seats (id),
    status_id    INT NOT NULL REFERENCES statuses (id),
    price        NUMERIC(10,2) NOT NULL CHECK (price >= 0)
);
CREATE UNIQUE INDEX ux_tickets_active_seat ON tickets (screening_id, seat_id) WHERE status_id IN (1, 2);
CREATE TABLE reviews (
    id          SERIAL PRIMARY KEY,
    film_id     INT NOT NULL REFERENCES films (id) ON DELETE CASCADE,
    client_id   INT NOT NULL REFERENCES clients (id),
    rating      INT NOT NULL CHECK (rating BETWEEN 1 AND 10),
    created_at  TIMESTAMP NOT NULL,
    review_text TEXT,
    UNIQUE (client_id, film_id)
);
CREATE TABLE review_replies (
    id         SERIAL PRIMARY KEY,
    review_id  INT NOT NULL REFERENCES reviews (id) ON DELETE CASCADE,
    client_id  INT NOT NULL REFERENCES clients (id),
    created_at TIMESTAMP NOT NULL,
    reply_text TEXT NOT NULL
);
CREATE TABLE review_reactions (
    review_id        INT NOT NULL REFERENCES reviews (id) ON DELETE CASCADE,
    client_id        INT NOT NULL REFERENCES clients (id),
    reaction_type_id INT NOT NULL REFERENCES reaction_types (id),
    PRIMARY KEY (review_id, client_id)
);
CREATE TABLE reply_reactions (
    reply_id         INT NOT NULL REFERENCES review_replies (id) ON DELETE CASCADE,
    client_id        INT NOT NULL REFERENCES clients (id),
    reaction_type_id INT NOT NULL REFERENCES reaction_types (id),
    PRIMARY KEY (reply_id, client_id)
);
INSERT INTO positions (name) VALUES ('Администратор'), ('Менеджер'), ('Продавец');
INSERT INTO age_limits (name) VALUES ('0+'), ('6+'), ('12+'), ('16+'), ('18+');
INSERT INTO statuses (name) VALUES ('забронировано'), ('оплачено'), ('возвращен'), ('отменен');
INSERT INTO reaction_types (name) VALUES ('нравится'), ('не нравится');
INSERT INTO show_formats (name) VALUES ('2D'), ('3D'), ('IMAX');