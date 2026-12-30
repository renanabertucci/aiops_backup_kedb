--
-- PostgreSQL database dump
--

\restrict mKcLQcVEwxcfVFgHB6zj1ISxaEYx1kzhWwppFQsc0hsylfeDnIdSLa4YDsCrpse

-- Dumped from database version 19.0
-- Dumped by pg_dump version 19.0

-- Started on 2026-12-30 16:40:35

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
-- TOC entry 9 (class 2615 OID 16394)
-- Name: ai; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA ai;


ALTER SCHEMA ai OWNER TO postgres;

--
-- TOC entry 8 (class 2615 OID 16393)
-- Name: catalogo; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA catalogo;


ALTER SCHEMA catalogo OWNER TO postgres;

--
-- TOC entry 7 (class 2615 OID 16392)
-- Name: core; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA core;


ALTER SCHEMA core OWNER TO postgres;

--
-- TOC entry 6 (class 2615 OID 16391)
-- Name: raw; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA raw;


ALTER SCHEMA raw OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 232 (class 1259 OID 16409)
-- Name: base_erros; Type: TABLE; Schema: catalogo; Owner: postgres
--

CREATE TABLE catalogo.base_erros (
    id bigint NOT NULL,
    ferramenta character varying(50) NOT NULL,
    codigo_erro character varying(50) NOT NULL,
    severidade character varying(20) NOT NULL,
    resumo text NOT NULL,
    causa_provavel text,
    acao_recomendada text,
    exige_chamado boolean DEFAULT false,
    atualizado_em timestamp with time zone DEFAULT now()
);


ALTER TABLE catalogo.base_erros OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 16408)
-- Name: base_erros_id_seq; Type: SEQUENCE; Schema: catalogo; Owner: postgres
--

CREATE SEQUENCE catalogo.base_erros_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE catalogo.base_erros_id_seq OWNER TO postgres;

--
-- TOC entry 5092 (class 0 OID 0)
-- Dependencies: 231
-- Name: base_erros_id_seq; Type: SEQUENCE OWNED BY; Schema: catalogo; Owner: postgres
--

ALTER SEQUENCE catalogo.base_erros_id_seq OWNED BY catalogo.base_erros.id;


--
-- TOC entry 234 (class 1259 OID 16427)
-- Name: incidentes_backup; Type: TABLE; Schema: core; Owner: postgres
--

CREATE TABLE core.incidentes_backup (
    id bigint NOT NULL,
    raw_id bigint,
    ferramenta character varying(50) NOT NULL,
    no_cliente character varying(100) NOT NULL,
    data_evento timestamp with time zone NOT NULL,
    codigo_erro character varying(50),
    mensagem text NOT NULL,
    hash_mensagem text,
    severidade character varying(20),
    status_chamado character varying(30) DEFAULT 'aberto'::character varying,
    criado_em timestamp with time zone DEFAULT now()
);


ALTER TABLE core.incidentes_backup OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 16426)
-- Name: incidentes_backup_id_seq; Type: SEQUENCE; Schema: core; Owner: postgres
--

CREATE SEQUENCE core.incidentes_backup_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE core.incidentes_backup_id_seq OWNER TO postgres;

--
-- TOC entry 5093 (class 0 OID 0)
-- Dependencies: 233
-- Name: incidentes_backup_id_seq; Type: SEQUENCE OWNED BY; Schema: core; Owner: postgres
--

ALTER SEQUENCE core.incidentes_backup_id_seq OWNED BY core.incidentes_backup.id;


--
-- TOC entry 230 (class 1259 OID 16396)
-- Name: logs_ingestao_bruta; Type: TABLE; Schema: raw; Owner: postgres
--

CREATE TABLE raw.logs_ingestao_bruta (
    id bigint NOT NULL,
    ferramenta character varying(50) NOT NULL,
    arquivo_origem text,
    payload_json jsonb NOT NULL,
    data_ingestao timestamp with time zone DEFAULT now()
);


ALTER TABLE raw.logs_ingestao_bruta OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 16395)
-- Name: logs_ingestao_bruta_id_seq; Type: SEQUENCE; Schema: raw; Owner: postgres
--

CREATE SEQUENCE raw.logs_ingestao_bruta_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE raw.logs_ingestao_bruta_id_seq OWNER TO postgres;

--
-- TOC entry 5094 (class 0 OID 0)
-- Dependencies: 229
-- Name: logs_ingestao_bruta_id_seq; Type: SEQUENCE OWNED BY; Schema: raw; Owner: postgres
--

ALTER SEQUENCE raw.logs_ingestao_bruta_id_seq OWNED BY raw.logs_ingestao_bruta.id;


--
-- TOC entry 4917 (class 2604 OID 16412)
-- Name: base_erros id; Type: DEFAULT; Schema: catalogo; Owner: postgres
--

ALTER TABLE ONLY catalogo.base_erros ALTER COLUMN id SET DEFAULT nextval('catalogo.base_erros_id_seq'::regclass);


--
-- TOC entry 4920 (class 2604 OID 16430)
-- Name: incidentes_backup id; Type: DEFAULT; Schema: core; Owner: postgres
--

ALTER TABLE ONLY core.incidentes_backup ALTER COLUMN id SET DEFAULT nextval('core.incidentes_backup_id_seq'::regclass);


--
-- TOC entry 4915 (class 2604 OID 16399)
-- Name: logs_ingestao_bruta id; Type: DEFAULT; Schema: raw; Owner: postgres
--

ALTER TABLE ONLY raw.logs_ingestao_bruta ALTER COLUMN id SET DEFAULT nextval('raw.logs_ingestao_bruta_id_seq'::regclass);


--
-- TOC entry 4926 (class 2606 OID 16425)
-- Name: base_erros base_erros_ferramenta_codigo_erro_key; Type: CONSTRAINT; Schema: catalogo; Owner: postgres
--

ALTER TABLE ONLY catalogo.base_erros
    ADD CONSTRAINT base_erros_ferramenta_codigo_erro_key UNIQUE (ferramenta, codigo_erro);


--
-- TOC entry 4928 (class 2606 OID 16423)
-- Name: base_erros base_erros_pkey; Type: CONSTRAINT; Schema: catalogo; Owner: postgres
--

ALTER TABLE ONLY catalogo.base_erros
    ADD CONSTRAINT base_erros_pkey PRIMARY KEY (id);


--
-- TOC entry 4932 (class 2606 OID 16441)
-- Name: incidentes_backup incidentes_backup_pkey; Type: CONSTRAINT; Schema: core; Owner: postgres
--

ALTER TABLE ONLY core.incidentes_backup
    ADD CONSTRAINT incidentes_backup_pkey PRIMARY KEY (id);


--
-- TOC entry 4924 (class 2606 OID 16407)
-- Name: logs_ingestao_bruta logs_ingestao_bruta_pkey; Type: CONSTRAINT; Schema: raw; Owner: postgres
--

ALTER TABLE ONLY raw.logs_ingestao_bruta
    ADD CONSTRAINT logs_ingestao_bruta_pkey PRIMARY KEY (id);


--
-- TOC entry 4929 (class 1259 OID 16448)
-- Name: idx_incidentes_data_evento; Type: INDEX; Schema: core; Owner: postgres
--

CREATE INDEX idx_incidentes_data_evento ON core.incidentes_backup USING btree (data_evento DESC);


--
-- TOC entry 4930 (class 1259 OID 16447)
-- Name: idx_incidentes_ferramenta_codigo; Type: INDEX; Schema: core; Owner: postgres
--

CREATE INDEX idx_incidentes_ferramenta_codigo ON core.incidentes_backup USING btree (ferramenta, codigo_erro);


--
-- TOC entry 4933 (class 2606 OID 16442)
-- Name: incidentes_backup incidentes_backup_raw_id_fkey; Type: FK CONSTRAINT; Schema: core; Owner: postgres
--

ALTER TABLE ONLY core.incidentes_backup
    ADD CONSTRAINT incidentes_backup_raw_id_fkey FOREIGN KEY (raw_id) REFERENCES raw.logs_ingestao_bruta(id);


-- Completed on 2026-12-30 16:40:35

--
-- PostgreSQL database dump complete
--

\unrestrict mKcLQcVEwxcfVFgHB6zj1ISxaEYx1kzhWwppFQsc0hsylfeDnIdSLa4YDsCrpse

