--
-- PostgreSQL database dump
--

-- Dumped from database version 17.2 (Debian 17.2-1.pgdg120+1)
-- Dumped by pg_dump version 17.2 (Debian 17.2-1.pgdg120+1)

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: verifica_biglietto_valido(integer); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.verifica_biglietto_valido(p_id_biglietto integer) RETURNS boolean
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_stato_biglietto   VARCHAR(20);
    v_data_viaggio      DATE;
    v_stato_pagamento   VARCHAR(20);
BEGIN
    SELECT
        b.stato,
        b.data_viaggio,
        pg.stato_pagamento
    INTO
        v_stato_biglietto,
        v_data_viaggio,
        v_stato_pagamento
    FROM biglietti b
    JOIN prenotazioni p
        ON p.id = b.id_prenotazione
    JOIN pagamenti pg
        ON pg.id = p.id_pagamento
    WHERE b.id = p_id_biglietto;

    IF NOT FOUND THEN
        RETURN FALSE;
    END IF;

    IF v_stato_biglietto = 'attivo'
       AND v_data_viaggio >= CURRENT_DATE
       AND v_stato_pagamento = 'completato' THEN
        RETURN TRUE;
    ELSE
        RETURN FALSE;
    END IF;
END;
$$;


ALTER FUNCTION public.verifica_biglietto_valido(p_id_biglietto integer) OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: biglietti; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.biglietti (
    id integer NOT NULL,
    id_prenotazione integer NOT NULL,
    id_passeggero integer NOT NULL,
    id_tratta integer NOT NULL,
    data_emissione timestamp without time zone NOT NULL,
    prezzo numeric(8,2),
    stato character varying(20),
    data_viaggio date NOT NULL,
    CONSTRAINT biglietti_stato_check CHECK (((stato)::text = ANY ((ARRAY['attivo'::character varying, 'usato'::character varying, 'annullato'::character varying])::text[])))
);


ALTER TABLE public.biglietti OWNER TO postgres;

--
-- Name: biglietti_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.biglietti_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.biglietti_id_seq OWNER TO postgres;

--
-- Name: biglietti_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.biglietti_id_seq OWNED BY public.biglietti.id;


--
-- Name: cambi; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.cambi (
    id integer NOT NULL,
    id_tratta_partenza integer NOT NULL,
    id_tratta_arrivo integer NOT NULL,
    localita character varying(100),
    tempo_attesa interval,
    note text
);


ALTER TABLE public.cambi OWNER TO postgres;

--
-- Name: cambi_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.cambi_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.cambi_id_seq OWNER TO postgres;

--
-- Name: cambi_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.cambi_id_seq OWNED BY public.cambi.id;


--
-- Name: conducenti; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.conducenti (
    id integer NOT NULL,
    nome character varying(50) NOT NULL,
    cognome character varying(50) NOT NULL,
    telefono character varying(20),
    anzianita_viaggi integer
);


ALTER TABLE public.conducenti OWNER TO postgres;

--
-- Name: conducenti_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.conducenti_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.conducenti_id_seq OWNER TO postgres;

--
-- Name: conducenti_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.conducenti_id_seq OWNED BY public.conducenti.id;


--
-- Name: mezzi; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.mezzi (
    id integer NOT NULL,
    targa character varying(20) NOT NULL,
    tipologia character varying(30) NOT NULL,
    modello character varying(50),
    capienza integer,
    paese_operativo character varying(50),
    stato boolean NOT NULL
);


ALTER TABLE public.mezzi OWNER TO postgres;

--
-- Name: mezzi_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.mezzi_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.mezzi_id_seq OWNER TO postgres;

--
-- Name: mezzi_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.mezzi_id_seq OWNED BY public.mezzi.id;


--
-- Name: pagamenti; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pagamenti (
    id integer NOT NULL,
    importo numeric(8,2) NOT NULL,
    data_pagamento timestamp without time zone NOT NULL,
    stato_pagamento character varying(20),
    sistema_pagamento character varying(50) NOT NULL,
    CONSTRAINT pagamenti_stato_pagamento_check CHECK (((stato_pagamento)::text = ANY ((ARRAY['completato'::character varying, 'in verifica'::character varying, 'rimborsato'::character varying])::text[])))
);


ALTER TABLE public.pagamenti OWNER TO postgres;

--
-- Name: pagamenti_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.pagamenti_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.pagamenti_id_seq OWNER TO postgres;

--
-- Name: pagamenti_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.pagamenti_id_seq OWNED BY public.pagamenti.id;


--
-- Name: passeggeri; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.passeggeri (
    id integer NOT NULL,
    nome character varying(50) NOT NULL,
    cognome character varying(50) NOT NULL,
    email character varying(100),
    telefono character varying(20),
    paese character varying(50),
    data_nascita date
);


ALTER TABLE public.passeggeri OWNER TO postgres;

--
-- Name: passeggeri_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.passeggeri_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.passeggeri_id_seq OWNER TO postgres;

--
-- Name: passeggeri_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.passeggeri_id_seq OWNED BY public.passeggeri.id;


--
-- Name: prenotazioni; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.prenotazioni (
    id integer NOT NULL,
    id_passeggero_intestatario integer NOT NULL,
    id_pagamento integer,
    data_prenotazione timestamp without time zone NOT NULL,
    stato_prenotazione character varying(20),
    canale_vendita character varying(50) NOT NULL,
    note text,
    CONSTRAINT prenotazioni_stato_prenotazione_check CHECK (((stato_prenotazione)::text = ANY ((ARRAY['confermata'::character varying, 'annullata'::character varying, 'in attesa'::character varying])::text[])))
);


ALTER TABLE public.prenotazioni OWNER TO postgres;

--
-- Name: prenotazioni_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.prenotazioni_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.prenotazioni_id_seq OWNER TO postgres;

--
-- Name: prenotazioni_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.prenotazioni_id_seq OWNED BY public.prenotazioni.id;


--
-- Name: tratte; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.tratte (
    id integer NOT NULL,
    origine character varying(100) NOT NULL,
    destinazione character varying(100) NOT NULL,
    durata_prevista interval,
    paese character varying(50)
);


ALTER TABLE public.tratte OWNER TO postgres;

--
-- Name: tratte_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.tratte_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.tratte_id_seq OWNER TO postgres;

--
-- Name: tratte_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.tratte_id_seq OWNED BY public.tratte.id;


--
-- Name: viaggi; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.viaggi (
    id integer NOT NULL,
    id_tratta integer NOT NULL,
    data_partenza timestamp without time zone NOT NULL,
    esito boolean NOT NULL,
    id_mezzo integer NOT NULL,
    id_conducente integer NOT NULL
);


ALTER TABLE public.viaggi OWNER TO postgres;

--
-- Name: viaggi_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.viaggi_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.viaggi_id_seq OWNER TO postgres;

--
-- Name: viaggi_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.viaggi_id_seq OWNED BY public.viaggi.id;


--
-- Name: biglietti id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.biglietti ALTER COLUMN id SET DEFAULT nextval('public.biglietti_id_seq'::regclass);


--
-- Name: cambi id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cambi ALTER COLUMN id SET DEFAULT nextval('public.cambi_id_seq'::regclass);


--
-- Name: conducenti id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.conducenti ALTER COLUMN id SET DEFAULT nextval('public.conducenti_id_seq'::regclass);


--
-- Name: mezzi id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mezzi ALTER COLUMN id SET DEFAULT nextval('public.mezzi_id_seq'::regclass);


--
-- Name: pagamenti id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pagamenti ALTER COLUMN id SET DEFAULT nextval('public.pagamenti_id_seq'::regclass);


--
-- Name: passeggeri id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.passeggeri ALTER COLUMN id SET DEFAULT nextval('public.passeggeri_id_seq'::regclass);


--
-- Name: prenotazioni id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prenotazioni ALTER COLUMN id SET DEFAULT nextval('public.prenotazioni_id_seq'::regclass);


--
-- Name: tratte id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tratte ALTER COLUMN id SET DEFAULT nextval('public.tratte_id_seq'::regclass);


--
-- Name: viaggi id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.viaggi ALTER COLUMN id SET DEFAULT nextval('public.viaggi_id_seq'::regclass);


--
-- Data for Name: biglietti; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.biglietti (id, id_prenotazione, id_passeggero, id_tratta, data_emissione, prezzo, stato, data_viaggio) FROM stdin;
1	1	1	1	2025-12-20 10:00:00	25.50	attivo	2026-01-10
2	2	2	1	2025-12-21 11:30:00	40.00	attivo	2026-01-10
3	2	2	2	2025-12-21 11:31:00	50.50	attivo	2026-01-10
4	3	3	3	2025-12-22 09:15:00	18.00	annullato	2026-01-11
5	4	4	4	2025-12-23 14:45:00	35.00	attivo	2026-01-11
6	5	5	5	2025-12-24 16:20:00	60.00	attivo	2026-01-12
7	6	6	6	2025-12-25 10:10:00	55.00	attivo	2026-01-13
8	7	1	1	2025-12-26 09:00:00	22.00	attivo	2026-01-11
9	7	2	1	2025-12-26 09:01:00	22.00	attivo	2026-01-11
\.


--
-- Data for Name: cambi; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.cambi (id, id_tratta_partenza, id_tratta_arrivo, localita, tempo_attesa, note) FROM stdin;
1	1	2	Bologna Autostazione	01:00:00	Connessione Milano-Bari con 1 ora di attesa
2	3	4	Napoli Stazione Bus	00:45:00	Connessione Roma-Bari via Napoli
3	7	1	Milano Lampugnano	00:30:00	Connessione Torino-Milano-Bologna
4	1	3	Bologna Autostazione	02:00:00	Esempio di cambio alternativo Milano-Roma via Bologna
\.


--
-- Data for Name: conducenti; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.conducenti (id, nome, cognome, telefono, anzianita_viaggi) FROM stdin;
1	Marco	Rossi	+39333111000	10
2	Giulia	Verdi	+39333999000	5
3	Manuel	Rizzo	+34650123456	7
4	Paolo	Gatti	+39333222333	15
\.


--
-- Data for Name: mezzi; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.mezzi (id, targa, tipologia, modello, capienza, paese_operativo, stato) FROM stdin;
1	MB100AA	Autobus	Setra S415	52	Italia	t
2	MB200BB	Autobus	Mercedes Tourismo	55	Italia	t
3	MB300CC	Minibus	Iveco Daily	30	Spagna	t
4	MB400DD	Autobus	Renault Iliade	50	Francia	f
5	MB500EE	Autobus	Neoplan Cityliner	54	Italia	t
\.


--
-- Data for Name: pagamenti; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.pagamenti (id, importo, data_pagamento, stato_pagamento, sistema_pagamento) FROM stdin;
1	25.50	2025-12-20 10:05:00	completato	Carta di credito
2	90.50	2025-12-21 11:35:00	completato	App mobile
3	18.00	2025-12-22 09:20:00	rimborsato	Contanti
4	35.00	2025-12-23 14:50:00	in verifica	SoftPOS
5	60.00	2025-12-24 16:25:00	completato	Carta di debito
6	55.00	2025-12-25 10:20:00	completato	Carta di credito
7	44.00	2025-12-26 09:10:00	completato	Bonifico bancario
\.


--
-- Data for Name: passeggeri; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.passeggeri (id, nome, cognome, email, telefono, paese, data_nascita) FROM stdin;
1	Luca	Martini	luca.martini@example.com	+39333111222	Italia	1990-05-12
2	Sara	Bianchi	sara.bianchi@example.com	+39333444555	Italia	1985-09-23
3	Carlos	Garcia	carlos.garcia@example.com	+34655566777	Spagna	1992-02-10
4	Claire	Dubois	claire.dubois@example.com	+33788889999	Francia	1988-11-30
5	Marco	Neri	marco.neri@example.com	+39333777111	Italia	1995-03-05
6	Elena	Russo	elena.russo@example.com	+39333666222	Italia	1993-07-19
7	Javier	Moreno	javier.moreno@example.com	+34650111223	Spagna	1987-01-08
8	Sophie	Leroy	sophie.leroy@example.com	+33777778888	Francia	1991-10-02
\.


--
-- Data for Name: prenotazioni; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.prenotazioni (id, id_passeggero_intestatario, id_pagamento, data_prenotazione, stato_prenotazione, canale_vendita, note) FROM stdin;
1	1	1	2025-12-20 09:55:00	confermata	e-commerce web	Milano-Bologna, viaggio lavoro
2	2	2	2025-12-21 11:20:00	confermata	mobile app	Milano-Bari con cambio a Bologna
3	3	3	2025-12-22 09:10:00	annullata	negozio fisico	Roma-Napoli, annullata per malattia
4	4	4	2025-12-23 14:40:00	in attesa	call center	Napoli-Bari, cambio possibile
5	5	5	2025-12-24 16:10:00	confermata	onboard bus	Madrid-Barcellona, acquisto a bordo
6	6	6	2025-12-25 10:00:00	confermata	e-commerce web	Parigi-Lione
7	1	7	2025-12-26 08:50:00	confermata	mobile app	Milano-Bologna, Luca + Sara
\.


--
-- Data for Name: tratte; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.tratte (id, origine, destinazione, durata_prevista, paese) FROM stdin;
1	Milano	Bologna	02:30:00	Italia
2	Bologna	Bari	06:00:00	Italia
3	Roma	Napoli	02:00:00	Italia
4	Napoli	Bari	04:00:00	Italia
5	Madrid	Barcellona	07:00:00	Spagna
6	Parigi	Lione	05:00:00	Francia
7	Torino	Milano	01:45:00	Italia
\.


--
-- Data for Name: viaggi; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.viaggi (id, id_tratta, data_partenza, esito, id_mezzo, id_conducente) FROM stdin;
1	1	2026-01-10 08:00:00	t	1	1
2	1	2026-01-10 15:00:00	f	2	2
3	1	2026-01-11 09:00:00	t	5	4
4	2	2026-01-10 12:00:00	t	1	1
5	2	2026-01-11 13:00:00	t	2	2
6	3	2026-01-11 09:00:00	t	1	2
7	3	2026-01-11 18:00:00	f	5	4
8	4	2026-01-11 12:30:00	t	1	1
9	4	2026-01-11 20:30:00	t	2	2
10	5	2026-01-12 07:30:00	t	3	3
11	6	2026-01-13 10:15:00	f	4	2
12	7	2026-01-09 07:00:00	t	5	4
13	7	2026-01-10 07:00:00	t	5	4
\.


--
-- Name: biglietti_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.biglietti_id_seq', 9, true);


--
-- Name: cambi_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.cambi_id_seq', 4, true);


--
-- Name: conducenti_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.conducenti_id_seq', 4, true);


--
-- Name: mezzi_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.mezzi_id_seq', 5, true);


--
-- Name: pagamenti_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.pagamenti_id_seq', 7, true);


--
-- Name: passeggeri_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.passeggeri_id_seq', 8, true);


--
-- Name: prenotazioni_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.prenotazioni_id_seq', 7, true);


--
-- Name: tratte_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.tratte_id_seq', 7, true);


--
-- Name: viaggi_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.viaggi_id_seq', 13, true);


--
-- Name: biglietti biglietti_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.biglietti
    ADD CONSTRAINT biglietti_pkey PRIMARY KEY (id);


--
-- Name: cambi cambi_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cambi
    ADD CONSTRAINT cambi_pkey PRIMARY KEY (id);


--
-- Name: conducenti conducenti_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.conducenti
    ADD CONSTRAINT conducenti_pkey PRIMARY KEY (id);


--
-- Name: mezzi mezzi_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mezzi
    ADD CONSTRAINT mezzi_pkey PRIMARY KEY (id);


--
-- Name: pagamenti pagamenti_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pagamenti
    ADD CONSTRAINT pagamenti_pkey PRIMARY KEY (id);


--
-- Name: passeggeri passeggeri_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.passeggeri
    ADD CONSTRAINT passeggeri_pkey PRIMARY KEY (id);


--
-- Name: prenotazioni prenotazioni_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prenotazioni
    ADD CONSTRAINT prenotazioni_pkey PRIMARY KEY (id);


--
-- Name: tratte tratte_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.tratte
    ADD CONSTRAINT tratte_pkey PRIMARY KEY (id);


--
-- Name: mezzi uq_mezzi_targa; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.mezzi
    ADD CONSTRAINT uq_mezzi_targa UNIQUE (targa);


--
-- Name: viaggi uq_viaggi_tratta_data_mezzo; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.viaggi
    ADD CONSTRAINT uq_viaggi_tratta_data_mezzo UNIQUE (id_tratta, data_partenza, id_mezzo);


--
-- Name: viaggi viaggi_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.viaggi
    ADD CONSTRAINT viaggi_pkey PRIMARY KEY (id);


--
-- Name: idx_biglietti_passeggero; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_biglietti_passeggero ON public.biglietti USING btree (id_passeggero);


--
-- Name: idx_biglietti_prenotazione; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_biglietti_prenotazione ON public.biglietti USING btree (id_prenotazione);


--
-- Name: idx_cambi_tratta_partenza; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_cambi_tratta_partenza ON public.cambi USING btree (id_tratta_partenza);


--
-- Name: idx_pagamenti_stato; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_pagamenti_stato ON public.pagamenti USING btree (stato_pagamento);


--
-- Name: idx_prenotazioni_intestatario; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_prenotazioni_intestatario ON public.prenotazioni USING btree (id_passeggero_intestatario);


--
-- Name: idx_viaggi_tratta_data; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_viaggi_tratta_data ON public.viaggi USING btree (id_tratta, data_partenza);


--
-- Name: biglietti biglietti_id_passeggero_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.biglietti
    ADD CONSTRAINT biglietti_id_passeggero_fkey FOREIGN KEY (id_passeggero) REFERENCES public.passeggeri(id);


--
-- Name: biglietti biglietti_id_prenotazione_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.biglietti
    ADD CONSTRAINT biglietti_id_prenotazione_fkey FOREIGN KEY (id_prenotazione) REFERENCES public.prenotazioni(id);


--
-- Name: biglietti biglietti_id_tratta_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.biglietti
    ADD CONSTRAINT biglietti_id_tratta_fkey FOREIGN KEY (id_tratta) REFERENCES public.tratte(id);


--
-- Name: cambi cambi_id_tratta_arrivo_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cambi
    ADD CONSTRAINT cambi_id_tratta_arrivo_fkey FOREIGN KEY (id_tratta_arrivo) REFERENCES public.tratte(id);


--
-- Name: cambi cambi_id_tratta_partenza_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.cambi
    ADD CONSTRAINT cambi_id_tratta_partenza_fkey FOREIGN KEY (id_tratta_partenza) REFERENCES public.tratte(id);


--
-- Name: prenotazioni prenotazioni_id_pagamento_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prenotazioni
    ADD CONSTRAINT prenotazioni_id_pagamento_fkey FOREIGN KEY (id_pagamento) REFERENCES public.pagamenti(id);


--
-- Name: prenotazioni prenotazioni_id_passeggero_intestatario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prenotazioni
    ADD CONSTRAINT prenotazioni_id_passeggero_intestatario_fkey FOREIGN KEY (id_passeggero_intestatario) REFERENCES public.passeggeri(id);


--
-- Name: viaggi viaggi_id_conducente_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.viaggi
    ADD CONSTRAINT viaggi_id_conducente_fkey FOREIGN KEY (id_conducente) REFERENCES public.conducenti(id);


--
-- Name: viaggi viaggi_id_mezzo_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.viaggi
    ADD CONSTRAINT viaggi_id_mezzo_fkey FOREIGN KEY (id_mezzo) REFERENCES public.mezzi(id);


--
-- Name: viaggi viaggi_id_tratta_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.viaggi
    ADD CONSTRAINT viaggi_id_tratta_fkey FOREIGN KEY (id_tratta) REFERENCES public.tratte(id);


--
-- PostgreSQL database dump complete
--

