--
-- PostgreSQL database dump
--

\restrict UDt0FeaBYb1t8dLqxzBoA9vvA07CmbslWeRWK1mc8EkSRdZCicinuzBXhCQKgrP

-- Dumped from database version 16.16
-- Dumped by pg_dump version 16.16

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: dim_antecedents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dim_antecedents (
    antecedents_key integer NOT NULL,
    priors_count integer NOT NULL,
    juv_fel_count integer NOT NULL,
    juv_misd_count integer NOT NULL,
    juv_other_count integer NOT NULL
);


--
-- Name: dim_antecedents_antecedents_key_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dim_antecedents_antecedents_key_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dim_antecedents_antecedents_key_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dim_antecedents_antecedents_key_seq OWNED BY public.dim_antecedents.antecedents_key;


--
-- Name: dim_infraction; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dim_infraction (
    infraction_key integer NOT NULL,
    c_charge_degree character varying NOT NULL,
    c_charge_desc character varying NOT NULL
);


--
-- Name: dim_infraction_infraction_key_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dim_infraction_infraction_key_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dim_infraction_infraction_key_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dim_infraction_infraction_key_seq OWNED BY public.dim_infraction.infraction_key;


--
-- Name: dim_personne; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.dim_personne (
    personne_key integer NOT NULL,
    id integer NOT NULL,
    age integer NOT NULL,
    sex character varying NOT NULL,
    race character varying NOT NULL
);


--
-- Name: dim_personne_personne_key_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.dim_personne_personne_key_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: dim_personne_personne_key_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.dim_personne_personne_key_seq OWNED BY public.dim_personne.personne_key;


--
-- Name: fct_evaluations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.fct_evaluations (
    evaluation_key integer NOT NULL,
    personne_key integer NOT NULL,
    infraction_key integer NOT NULL,
    antecedents_key integer NOT NULL,
    nombre_evaluations integer DEFAULT 1 NOT NULL,
    days_b_screening_arrest double precision NOT NULL,
    two_year_recid integer NOT NULL,
    decile_score integer NOT NULL,
    CONSTRAINT ck_decile_score CHECK (((decile_score >= 1) AND (decile_score <= 10))),
    CONSTRAINT ck_two_year_recid CHECK ((two_year_recid = ANY (ARRAY[0, 1])))
);


--
-- Name: fct_evaluations_evaluation_key_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.fct_evaluations_evaluation_key_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: fct_evaluations_evaluation_key_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.fct_evaluations_evaluation_key_seq OWNED BY public.fct_evaluations.evaluation_key;


--
-- Name: dim_antecedents antecedents_key; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dim_antecedents ALTER COLUMN antecedents_key SET DEFAULT nextval('public.dim_antecedents_antecedents_key_seq'::regclass);


--
-- Name: dim_infraction infraction_key; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dim_infraction ALTER COLUMN infraction_key SET DEFAULT nextval('public.dim_infraction_infraction_key_seq'::regclass);


--
-- Name: dim_personne personne_key; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dim_personne ALTER COLUMN personne_key SET DEFAULT nextval('public.dim_personne_personne_key_seq'::regclass);


--
-- Name: fct_evaluations evaluation_key; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fct_evaluations ALTER COLUMN evaluation_key SET DEFAULT nextval('public.fct_evaluations_evaluation_key_seq'::regclass);


--
-- Name: dim_antecedents dim_antecedents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dim_antecedents
    ADD CONSTRAINT dim_antecedents_pkey PRIMARY KEY (antecedents_key);


--
-- Name: dim_infraction dim_infraction_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dim_infraction
    ADD CONSTRAINT dim_infraction_pkey PRIMARY KEY (infraction_key);


--
-- Name: dim_personne dim_personne_id_source_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dim_personne
    ADD CONSTRAINT dim_personne_id_source_key UNIQUE (id);


--
-- Name: dim_personne dim_personne_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.dim_personne
    ADD CONSTRAINT dim_personne_pkey PRIMARY KEY (personne_key);


--
-- Name: fct_evaluations fct_evaluations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fct_evaluations
    ADD CONSTRAINT fct_evaluations_pkey PRIMARY KEY (evaluation_key);


--
-- Name: fct_evaluations fct_evaluations_antecedents_key_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fct_evaluations
    ADD CONSTRAINT fct_evaluations_antecedents_key_fkey FOREIGN KEY (antecedents_key) REFERENCES public.dim_antecedents(antecedents_key);


--
-- Name: fct_evaluations fct_evaluations_infraction_key_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fct_evaluations
    ADD CONSTRAINT fct_evaluations_infraction_key_fkey FOREIGN KEY (infraction_key) REFERENCES public.dim_infraction(infraction_key);


--
-- Name: fct_evaluations fct_evaluations_personne_key_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fct_evaluations
    ADD CONSTRAINT fct_evaluations_personne_key_fkey FOREIGN KEY (personne_key) REFERENCES public.dim_personne(personne_key);


--
-- PostgreSQL database dump complete
--

\unrestrict UDt0FeaBYb1t8dLqxzBoA9vvA07CmbslWeRWK1mc8EkSRdZCicinuzBXhCQKgrP

