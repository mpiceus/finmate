--
-- PostgreSQL database dump
--



-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-10-22 08:10:47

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 222 (class 1259 OID 16408)
-- Name: accounts; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.accounts (
    account_id bigint NOT NULL,
    user_id bigint NOT NULL,
    account_name character varying(100) NOT NULL,
    account_type character varying(20) NOT NULL,
    bank_name character varying(100),
    bank_account_number character varying(50),
    initial_balance numeric(15,2) DEFAULT 0 NOT NULL,
    status character varying(20) DEFAULT 'ACTIVE'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT accounts_account_type_check CHECK (((account_type)::text = ANY ((ARRAY['CASH'::character varying, 'REGULAR'::character varying, 'SAVINGS'::character varying])::text[]))),
    CONSTRAINT accounts_initial_balance_check CHECK ((initial_balance >= (0)::numeric)),
    CONSTRAINT accounts_status_check CHECK (((status)::text = ANY ((ARRAY['ACTIVE'::character varying, 'INACTIVE'::character varying])::text[])))
);

--
-- TOC entry 221 (class 1259 OID 16407)
-- Name: accounts_account_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.accounts ALTER COLUMN account_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.accounts_account_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 226 (class 1259 OID 16458)
-- Name: budgets; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.budgets (
    budget_id bigint NOT NULL,
    user_id bigint NOT NULL,
    name character varying(100) NOT NULL,
    limit_amount numeric(15,2) NOT NULL,
    start_date date NOT NULL,
    end_date date NOT NULL,
    alert_threshold numeric(5,2) DEFAULT 80 NOT NULL,
    status character varying(20) DEFAULT 'ACTIVE'::character varying NOT NULL,
    CONSTRAINT budgets_alert_threshold_check CHECK (((alert_threshold >= (0)::numeric) AND (alert_threshold <= (100)::numeric))),
    CONSTRAINT budgets_limit_amount_check CHECK ((limit_amount > (0)::numeric)),
    CONSTRAINT budgets_status_check CHECK (((status)::text = ANY ((ARRAY['ACTIVE'::character varying, 'INACTIVE'::character varying])::text[]))),
    CONSTRAINT ck_budgets_dates CHECK ((end_date >= start_date))
);

--
-- TOC entry 225 (class 1259 OID 16457)
-- Name: budgets_budget_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.budgets ALTER COLUMN budget_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.budgets_budget_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 224 (class 1259 OID 16432)
-- Name: categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.categories (
    category_id bigint NOT NULL,
    user_id bigint NOT NULL,
    category_name character varying(100) NOT NULL,
    category_type character varying(20) NOT NULL,
    icon character varying(100),
    need_type character varying(20),
    status character varying(20) DEFAULT 'ACTIVE'::character varying NOT NULL,
    parent_category_id bigint,
    CONSTRAINT categories_category_type_check CHECK (((category_type)::text = ANY ((ARRAY['INCOME'::character varying, 'EXPENSE'::character varying])::text[]))),
    CONSTRAINT categories_need_type_check CHECK (((need_type)::text = ANY ((ARRAY['ESSENTIAL'::character varying, 'WANT'::character varying])::text[]))),
    CONSTRAINT categories_status_check CHECK (((status)::text = ANY ((ARRAY['ACTIVE'::character varying, 'INACTIVE'::character varying])::text[]))),
    CONSTRAINT ck_categories_not_own_parent CHECK (((parent_category_id IS NULL) OR (parent_category_id <> category_id)))
);
--
-- TOC entry 223 (class 1259 OID 16431)
-- Name: categories_category_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.categories ALTER COLUMN category_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.categories_category_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 230 (class 1259 OID 16506)
-- Name: goal_contributions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.goal_contributions (
    contribution_id bigint NOT NULL,
    goal_id bigint NOT NULL,
    account_id bigint NOT NULL,
    amount numeric(15,2) NOT NULL,
    contribution_date date NOT NULL,
    note text,
    CONSTRAINT goal_contributions_amount_check CHECK ((amount > (0)::numeric))
);

--
-- TOC entry 229 (class 1259 OID 16505)
-- Name: goal_contributions_contribution_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.goal_contributions ALTER COLUMN contribution_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.goal_contributions_contribution_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 232 (class 1259 OID 16530)
-- Name: recurring_schedules; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.recurring_schedules (
    schedule_id bigint NOT NULL,
    account_id bigint NOT NULL,
    category_id bigint NOT NULL,
    name character varying(100) NOT NULL,
    transaction_type character varying(20) NOT NULL,
    amount numeric(15,2) NOT NULL,
    frequency character varying(20) NOT NULL,
    start_date date NOT NULL,
    end_date date,
    next_occurrence date NOT NULL,
    status character varying(20) DEFAULT 'ACTIVE'::character varying NOT NULL,
    CONSTRAINT ck_recurring_schedules_dates CHECK (((end_date IS NULL) OR (end_date >= start_date))),
    CONSTRAINT recurring_schedules_amount_check CHECK ((amount > (0)::numeric)),
    CONSTRAINT recurring_schedules_frequency_check CHECK (((frequency)::text = ANY ((ARRAY['DAILY'::character varying, 'WEEKLY'::character varying, 'MONTHLY'::character varying, 'YEARLY'::character varying])::text[]))),
    CONSTRAINT recurring_schedules_status_check CHECK (((status)::text = ANY ((ARRAY['ACTIVE'::character varying, 'PAUSED'::character varying, 'COMPLETED'::character varying])::text[]))),
    CONSTRAINT recurring_schedules_transaction_type_check CHECK (((transaction_type)::text = ANY ((ARRAY['INCOME'::character varying, 'EXPENSE'::character varying])::text[])))
);

--
-- TOC entry 231 (class 1259 OID 16529)
-- Name: recurring_schedules_schedule_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.recurring_schedules ALTER COLUMN schedule_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.recurring_schedules_schedule_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 228 (class 1259 OID 16483)
-- Name: saving_goals; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.saving_goals (
    goal_id bigint NOT NULL,
    user_id bigint NOT NULL,
    name character varying(100) NOT NULL,
    target_amount numeric(15,2) NOT NULL,
    start_date date NOT NULL,
    deadline date,
    description text,
    status character varying(20) DEFAULT 'IN_PROGRESS'::character varying NOT NULL,
    CONSTRAINT ck_saving_goals_deadline CHECK (((deadline IS NULL) OR (deadline >= start_date))),
    CONSTRAINT saving_goals_status_check CHECK (((status)::text = ANY ((ARRAY['IN_PROGRESS'::character varying, 'COMPLETED'::character varying, 'CANCELLED'::character varying])::text[]))),
    CONSTRAINT saving_goals_target_amount_check CHECK ((target_amount > (0)::numeric))
);
--
-- TOC entry 227 (class 1259 OID 16482)
-- Name: saving_goals_goal_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.saving_goals ALTER COLUMN goal_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.saving_goals_goal_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 234 (class 1259 OID 16562)
-- Name: transactions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.transactions (
    transaction_id bigint NOT NULL,
    account_id bigint NOT NULL,
    category_id bigint,
    schedule_id bigint,
    transaction_type character varying(20) NOT NULL,
    amount numeric(15,2) NOT NULL,
    transaction_date timestamp without time zone NOT NULL,
    note text,
    location character varying(255),
    image text,
    destination_account_id bigint,
    status character varying(20) DEFAULT 'COMPLETED'::character varying NOT NULL,
    CONSTRAINT ck_transactions_transfer CHECK (((((transaction_type)::text = 'TRANSFER'::text) AND (destination_account_id IS NOT NULL) AND (destination_account_id <> account_id) AND (category_id IS NULL)) OR (((transaction_type)::text = ANY ((ARRAY['INCOME'::character varying, 'EXPENSE'::character varying])::text[])) AND (destination_account_id IS NULL)))),
    CONSTRAINT transactions_amount_check CHECK ((amount > (0)::numeric)),
    CONSTRAINT transactions_status_check CHECK (((status)::text = ANY ((ARRAY['COMPLETED'::character varying, 'CANCELLED'::character varying])::text[]))),
    CONSTRAINT transactions_transaction_type_check CHECK (((transaction_type)::text = ANY ((ARRAY['INCOME'::character varying, 'EXPENSE'::character varying, 'TRANSFER'::character varying])::text[])))
);
--
-- TOC entry 233 (class 1259 OID 16561)
-- Name: transactions_transaction_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.transactions ALTER COLUMN transaction_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.transactions_transaction_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 220 (class 1259 OID 16390)
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    user_id bigint NOT NULL,
    full_name character varying(100) NOT NULL,
    email character varying(255) NOT NULL,
    password_hash text NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);

--
-- TOC entry 219 (class 1259 OID 16389)
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

ALTER TABLE public.users ALTER COLUMN user_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.users_user_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 4931 (class 2606 OID 16425)
-- Name: accounts accounts_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.accounts
    ADD CONSTRAINT accounts_pkey PRIMARY KEY (account_id);


--
-- TOC entry 4935 (class 2606 OID 16476)
-- Name: budgets budgets_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.budgets
    ADD CONSTRAINT budgets_pkey PRIMARY KEY (budget_id);


--
-- TOC entry 4933 (class 2606 OID 16446)
-- Name: categories categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (category_id);


--
-- TOC entry 4939 (class 2606 OID 16518)
-- Name: goal_contributions goal_contributions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goal_contributions
    ADD CONSTRAINT goal_contributions_pkey PRIMARY KEY (contribution_id);


--
-- TOC entry 4941 (class 2606 OID 16550)
-- Name: recurring_schedules recurring_schedules_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recurring_schedules
    ADD CONSTRAINT recurring_schedules_pkey PRIMARY KEY (schedule_id);


--
-- TOC entry 4937 (class 2606 OID 16499)
-- Name: saving_goals saving_goals_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.saving_goals
    ADD CONSTRAINT saving_goals_pkey PRIMARY KEY (goal_id);


--
-- TOC entry 4943 (class 2606 OID 16579)
-- Name: transactions transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT transactions_pkey PRIMARY KEY (transaction_id);


--
-- TOC entry 4927 (class 2606 OID 16406)
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- TOC entry 4929 (class 2606 OID 16404)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- TOC entry 4944 (class 2606 OID 16426)
-- Name: accounts fk_accounts_users; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.accounts
    ADD CONSTRAINT fk_accounts_users FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- TOC entry 4947 (class 2606 OID 16477)
-- Name: budgets fk_budgets_users; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.budgets
    ADD CONSTRAINT fk_budgets_users FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- TOC entry 4945 (class 2606 OID 16452)
-- Name: categories fk_categories_parent; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT fk_categories_parent FOREIGN KEY (parent_category_id) REFERENCES public.categories(category_id);


--
-- TOC entry 4946 (class 2606 OID 16447)
-- Name: categories fk_categories_users; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT fk_categories_users FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- TOC entry 4949 (class 2606 OID 16524)
-- Name: goal_contributions fk_goal_contributions_accounts; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goal_contributions
    ADD CONSTRAINT fk_goal_contributions_accounts FOREIGN KEY (account_id) REFERENCES public.accounts(account_id);


--
-- TOC entry 4950 (class 2606 OID 16519)
-- Name: goal_contributions fk_goal_contributions_goals; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.goal_contributions
    ADD CONSTRAINT fk_goal_contributions_goals FOREIGN KEY (goal_id) REFERENCES public.saving_goals(goal_id);


--
-- TOC entry 4951 (class 2606 OID 16551)
-- Name: recurring_schedules fk_recurring_schedules_accounts; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recurring_schedules
    ADD CONSTRAINT fk_recurring_schedules_accounts FOREIGN KEY (account_id) REFERENCES public.accounts(account_id);


--
-- TOC entry 4952 (class 2606 OID 16556)
-- Name: recurring_schedules fk_recurring_schedules_categories; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.recurring_schedules
    ADD CONSTRAINT fk_recurring_schedules_categories FOREIGN KEY (category_id) REFERENCES public.categories(category_id);


--
-- TOC entry 4948 (class 2606 OID 16500)
-- Name: saving_goals fk_saving_goals_users; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.saving_goals
    ADD CONSTRAINT fk_saving_goals_users FOREIGN KEY (user_id) REFERENCES public.users(user_id);


--
-- TOC entry 4953 (class 2606 OID 16580)
-- Name: transactions fk_transactions_accounts; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT fk_transactions_accounts FOREIGN KEY (account_id) REFERENCES public.accounts(account_id);


--
-- TOC entry 4954 (class 2606 OID 16585)
-- Name: transactions fk_transactions_categories; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT fk_transactions_categories FOREIGN KEY (category_id) REFERENCES public.categories(category_id);


--
-- TOC entry 4955 (class 2606 OID 16595)
-- Name: transactions fk_transactions_destination_accounts; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT fk_transactions_destination_accounts FOREIGN KEY (destination_account_id) REFERENCES public.accounts(account_id);


--
-- TOC entry 4956 (class 2606 OID 16590)
-- Name: transactions fk_transactions_schedules; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT fk_transactions_schedules FOREIGN KEY (schedule_id) REFERENCES public.recurring_schedules(schedule_id);


-- Completed on 2026-10-22 08:10:47

--
-- PostgreSQL database dump complete
--



