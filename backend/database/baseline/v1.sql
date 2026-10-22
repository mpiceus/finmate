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

ALTER TABLE public.accounts ALTER COLUMN account_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.accounts_account_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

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

ALTER TABLE public.budgets ALTER COLUMN budget_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.budgets_budget_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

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

ALTER TABLE public.categories ALTER COLUMN category_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.categories_category_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE public.goal_contributions (
    contribution_id bigint NOT NULL,
    goal_id bigint NOT NULL,
    account_id bigint NOT NULL,
    amount numeric(15,2) NOT NULL,
    contribution_date date NOT NULL,
    note text,
    CONSTRAINT goal_contributions_amount_check CHECK ((amount > (0)::numeric))
);

ALTER TABLE public.goal_contributions ALTER COLUMN contribution_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.goal_contributions_contribution_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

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

ALTER TABLE public.recurring_schedules ALTER COLUMN schedule_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.recurring_schedules_schedule_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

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

ALTER TABLE public.saving_goals ALTER COLUMN goal_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.saving_goals_goal_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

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

ALTER TABLE public.transactions ALTER COLUMN transaction_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.transactions_transaction_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

CREATE TABLE public.users (
    user_id bigint NOT NULL,
    full_name character varying(100) NOT NULL,
    email character varying(255) NOT NULL,
    password_hash text NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);

ALTER TABLE public.users ALTER COLUMN user_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.users_user_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);

ALTER TABLE ONLY public.accounts
    ADD CONSTRAINT accounts_pkey PRIMARY KEY (account_id);

ALTER TABLE ONLY public.budgets
    ADD CONSTRAINT budgets_pkey PRIMARY KEY (budget_id);

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT categories_pkey PRIMARY KEY (category_id);

ALTER TABLE ONLY public.goal_contributions
    ADD CONSTRAINT goal_contributions_pkey PRIMARY KEY (contribution_id);

ALTER TABLE ONLY public.recurring_schedules
    ADD CONSTRAINT recurring_schedules_pkey PRIMARY KEY (schedule_id);

ALTER TABLE ONLY public.saving_goals
    ADD CONSTRAINT saving_goals_pkey PRIMARY KEY (goal_id);

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT transactions_pkey PRIMARY KEY (transaction_id);

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);

ALTER TABLE ONLY public.accounts
    ADD CONSTRAINT fk_accounts_users FOREIGN KEY (user_id) REFERENCES public.users(user_id);

ALTER TABLE ONLY public.budgets
    ADD CONSTRAINT fk_budgets_users FOREIGN KEY (user_id) REFERENCES public.users(user_id);

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT fk_categories_parent FOREIGN KEY (parent_category_id) REFERENCES public.categories(category_id);

ALTER TABLE ONLY public.categories
    ADD CONSTRAINT fk_categories_users FOREIGN KEY (user_id) REFERENCES public.users(user_id);

ALTER TABLE ONLY public.goal_contributions
    ADD CONSTRAINT fk_goal_contributions_accounts FOREIGN KEY (account_id) REFERENCES public.accounts(account_id);

ALTER TABLE ONLY public.goal_contributions
    ADD CONSTRAINT fk_goal_contributions_goals FOREIGN KEY (goal_id) REFERENCES public.saving_goals(goal_id);

ALTER TABLE ONLY public.recurring_schedules
    ADD CONSTRAINT fk_recurring_schedules_accounts FOREIGN KEY (account_id) REFERENCES public.accounts(account_id);

ALTER TABLE ONLY public.recurring_schedules
    ADD CONSTRAINT fk_recurring_schedules_categories FOREIGN KEY (category_id) REFERENCES public.categories(category_id);

ALTER TABLE ONLY public.saving_goals
    ADD CONSTRAINT fk_saving_goals_users FOREIGN KEY (user_id) REFERENCES public.users(user_id);

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT fk_transactions_accounts FOREIGN KEY (account_id) REFERENCES public.accounts(account_id);

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT fk_transactions_categories FOREIGN KEY (category_id) REFERENCES public.categories(category_id);

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT fk_transactions_destination_accounts FOREIGN KEY (destination_account_id) REFERENCES public.accounts(account_id);

ALTER TABLE ONLY public.transactions
    ADD CONSTRAINT fk_transactions_schedules FOREIGN KEY (schedule_id) REFERENCES public.recurring_schedules(schedule_id);
