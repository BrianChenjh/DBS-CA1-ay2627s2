--
-- PostgreSQL database dump
--

\restrict dQflt5Z0QdAxX1kMlex8eraiH2SEf8ld9LhUI3R5NE3WeN4bYcHBjgZVclShdWg

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

-- Started on 2026-12-21 17:41:19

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
-- TOC entry 250 (class 1255 OID 25321)
-- Name: create_comment(integer, integer, integer, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.create_comment(p_review_id integer, p_member_id integer, p_parent_comment_id integer, p_comment_text text) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
    new_comment_id INTEGER;
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM review
        WHERE id = p_review_id
    ) THEN
        RAISE EXCEPTION 'Review does not exist';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM member
        WHERE id = p_member_id
    ) THEN
        RAISE EXCEPTION 'Member does not exist';
    END IF;

    IF p_comment_text IS NULL OR TRIM(p_comment_text) = '' THEN
        RAISE EXCEPTION 'Comment cannot be empty';
    END IF;

    IF p_parent_comment_id IS NULL THEN
        IF EXISTS (
            SELECT 1 FROM review
            WHERE id = p_review_id
            AND member_id = p_member_id
        ) THEN
            RAISE EXCEPTION 'You cannot comment directly on your own review';
        END IF;
    ELSE
        IF NOT EXISTS (
            SELECT 1 FROM comment
            WHERE id = p_parent_comment_id
            AND review_id = p_review_id
        ) THEN
            RAISE EXCEPTION 'Invalid parent comment';
        END IF;

        IF EXISTS (
            SELECT 1 FROM review r
            JOIN comment c ON r.id = c.review_id
            WHERE r.id = p_review_id
            AND r.member_id = p_member_id
            AND c.id = p_parent_comment_id
            AND c.member_id = p_member_id
        ) THEN
            RAISE EXCEPTION 'You can only reply to other members on your own review';
        END IF;
    END IF;

    INSERT INTO comment (
        review_id,
        member_id,
        parent_comment_id,
        comment_text
    )
    VALUES (
        p_review_id,
        p_member_id,
        p_parent_comment_id,
        p_comment_text
    )
    RETURNING id INTO new_comment_id;

    RETURN new_comment_id;
END;
$$;


--
-- TOC entry 249 (class 1255 OID 25317)
-- Name: create_review(integer, integer, integer, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.create_review(p_member_id integer, p_product_id integer, p_rating integer, p_review_text text) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE
    new_review_id INTEGER;
BEGIN
    IF p_rating IS NULL OR p_rating NOT BETWEEN 1 AND 5 THEN
        RAISE EXCEPTION 'Rating must be between 1 and 5';
    END IF;

    IF p_review_text IS NULL OR TRIM(p_review_text) = '' THEN
        RAISE EXCEPTION 'Review cannot be empty';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM member m
        JOIN member_role mr ON m.role = mr.id
        JOIN sale_order so ON m.id = so.member_id
        JOIN sale_order_item soi ON so.id = soi.sale_order_id
        WHERE m.id = p_member_id
        AND mr.name = 'USER'
        AND soi.product_id = p_product_id
        AND so.status = 'COMPLETED'
    ) THEN
        RAISE EXCEPTION 'You can only review products from completed orders';
    END IF;

    INSERT INTO review (member_id,product_id,rating,review_text)
    VALUES (p_member_id,p_product_id,p_rating,p_review_text)
    RETURNING id INTO new_review_id;

    RETURN new_review_id;
END;
$$;


--
-- TOC entry 241 (class 1255 OID 33511)
-- Name: delete_comment(integer, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.delete_comment(p_comment_id integer, p_member_id integer) RETURNS void
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_parent_comment_id INTEGER;
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM comment
        WHERE id = p_comment_id
    ) THEN
        RAISE EXCEPTION 'Comment does not exist';
    END IF;

    IF NOT EXISTS (
        SELECT 1 FROM comment
        WHERE id = p_comment_id
        AND member_id = p_member_id
    ) THEN
        RAISE EXCEPTION 'You can only delete your own comments';
    END IF;

    SELECT parent_comment_id
    INTO v_parent_comment_id
    FROM comment
    WHERE id = p_comment_id;

    UPDATE comment
    SET parent_comment_id = v_parent_comment_id
    WHERE parent_comment_id = p_comment_id;

    DELETE FROM comment
    WHERE id = p_comment_id
    AND member_id = p_member_id;
END;
$$;


--
-- TOC entry 234 (class 1255 OID 25319)
-- Name: delete_review(integer, integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.delete_review(p_review_id integer, p_member_id integer) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM review
        WHERE id = p_review_id
        AND member_id = p_member_id
    ) THEN
        RAISE EXCEPTION 'You can only delete your own reviews';
    END IF;

    DELETE FROM comment
    WHERE review_id = p_review_id;

    DELETE FROM review
    WHERE id = p_review_id
    AND member_id = p_member_id;
END;
$$;


--
-- TOC entry 236 (class 1255 OID 25322)
-- Name: get_comments(integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_comments(p_review_id integer) RETURNS TABLE(comment_id integer, review_id integer, member_id integer, username character varying, parent_comment_id integer, comment_text text, created_at timestamp without time zone)
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM review
        WHERE id = p_review_id
    ) THEN
        RAISE EXCEPTION 'Review does not exist';
    END IF;

    RETURN QUERY
    SELECT c.id, c.review_id, c.member_id,
           m.username, c.parent_comment_id,
           c.comment_text, c.created_at
    FROM comment c
    JOIN member m ON c.member_id = m.id
    WHERE c.review_id = p_review_id
    ORDER BY c.created_at, c.id;
END;
$$;


--
-- TOC entry 235 (class 1255 OID 25320)
-- Name: get_reviews(integer); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_reviews(p_member_id integer) RETURNS TABLE(review_id integer, product_id integer, product_name character varying, rating integer, review_text text, created_at timestamp without time zone, updated_at timestamp without time zone)
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM member
        WHERE id = p_member_id
    ) THEN
        RAISE EXCEPTION 'Member does not exist';
    END IF;

    RETURN QUERY
    SELECT r.id, r.product_id, p.name,
           r.rating, r.review_text,
           r.created_at, r.updated_at
    FROM review r
    JOIN product p ON r.product_id = p.id
    WHERE r.member_id = p_member_id;
END;
$$;


--
-- TOC entry 251 (class 1255 OID 33512)
-- Name: get_sale_order_summary(character, character varying, character varying); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.get_sale_order_summary(p_gender character, p_product_type character varying, p_sort_by character varying) RETURNS TABLE(product_type character varying, total_quantity numeric, total_sales numeric)
    LANGUAGE plpgsql
    AS $$
BEGIN
    RETURN QUERY
    SELECT p.product_type,
           SUM(soi.quantity),
           SUM(soi.quantity * p.unit_price)
    FROM member m
    JOIN sale_order so ON m.id = so.member_id
    JOIN sale_order_item soi ON so.id = soi.sale_order_id
    JOIN product p ON soi.product_id = p.id
    WHERE so.status = 'COMPLETED'
    AND (p_gender IS NULL OR m.gender = p_gender)
    AND (p_product_type IS NULL OR p.product_type = p_product_type)
    GROUP BY p.product_type
    ORDER BY
        CASE WHEN p_sort_by = 'quantity'
             THEN SUM(soi.quantity)
             ELSE SUM(soi.quantity * p.unit_price)
        END DESC,
        p.product_type;
END;
$$;


--
-- TOC entry 233 (class 1255 OID 25318)
-- Name: update_review(integer, integer, integer, text); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_review(p_review_id integer, p_member_id integer, p_rating integer, p_review_text text) RETURNS void
    LANGUAGE plpgsql
    AS $$
BEGIN
    IF p_rating IS NULL OR p_rating NOT BETWEEN 1 AND 5 THEN
        RAISE EXCEPTION 'Rating must be between 1 and 5';
    END IF;

    IF p_review_text IS NULL OR TRIM(p_review_text) = '' THEN
        RAISE EXCEPTION 'Review cannot be empty';
    END IF;

    UPDATE review
    SET rating = p_rating,
        review_text = p_review_text,
        updated_at = CURRENT_TIMESTAMP
    WHERE id = p_review_id
    AND member_id = p_member_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'You can only update your own reviews';
    END IF;
END;
$$;


--
-- TOC entry 232 (class 1259 OID 24885)
-- Name: comment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.comment (
    id integer NOT NULL,
    review_id integer NOT NULL,
    member_id integer NOT NULL,
    parent_comment_id integer,
    comment_text text NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_comment_text CHECK ((length(TRIM(BOTH FROM comment_text)) > 0))
);


--
-- TOC entry 231 (class 1259 OID 24884)
-- Name: comment_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.comment ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.comment_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 219 (class 1259 OID 24773)
-- Name: member; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.member (
    id integer NOT NULL,
    username character varying(50) NOT NULL,
    email character varying(50) NOT NULL,
    dob date NOT NULL,
    password character varying(255) NOT NULL,
    role integer NOT NULL,
    gender character(1) NOT NULL
);


--
-- TOC entry 220 (class 1259 OID 24783)
-- Name: member_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.member_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5086 (class 0 OID 0)
-- Dependencies: 220
-- Name: member_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.member_id_seq OWNED BY public.member.id;


--
-- TOC entry 221 (class 1259 OID 24784)
-- Name: member_role; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.member_role (
    id integer NOT NULL,
    name character varying(25)
);


--
-- TOC entry 222 (class 1259 OID 24788)
-- Name: member_role_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.member_role_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5087 (class 0 OID 0)
-- Dependencies: 222
-- Name: member_role_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.member_role_id_seq OWNED BY public.member_role.id;


--
-- TOC entry 223 (class 1259 OID 24789)
-- Name: product; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.product (
    id integer NOT NULL,
    name character varying(255),
    description text,
    unit_price numeric NOT NULL,
    stock_quantity numeric DEFAULT 0 NOT NULL,
    country character varying(100),
    product_type character varying(50),
    image_url character varying(255) DEFAULT '/images/product.png'::character varying,
    manufactured_on timestamp without time zone
);


--
-- TOC entry 224 (class 1259 OID 24799)
-- Name: product_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.product_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5088 (class 0 OID 0)
-- Dependencies: 224
-- Name: product_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.product_id_seq OWNED BY public.product.id;


--
-- TOC entry 230 (class 1259 OID 24856)
-- Name: review; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.review (
    id integer NOT NULL,
    member_id integer NOT NULL,
    product_id integer NOT NULL,
    rating integer NOT NULL,
    review_text text NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT chk_review_rating CHECK (((rating >= 1) AND (rating <= 5))),
    CONSTRAINT chk_review_text CHECK ((length(TRIM(BOTH FROM review_text)) > 0))
);


--
-- TOC entry 229 (class 1259 OID 24855)
-- Name: review_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.review ALTER COLUMN id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.review_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- TOC entry 225 (class 1259 OID 24800)
-- Name: sale_order; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sale_order (
    id integer NOT NULL,
    member_id integer,
    order_datetime timestamp without time zone NOT NULL,
    status character varying(10)
);


--
-- TOC entry 226 (class 1259 OID 24805)
-- Name: sale_order_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sale_order_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5089 (class 0 OID 0)
-- Dependencies: 226
-- Name: sale_order_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sale_order_id_seq OWNED BY public.sale_order.id;


--
-- TOC entry 227 (class 1259 OID 24806)
-- Name: sale_order_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.sale_order_item (
    id integer NOT NULL,
    sale_order_id integer NOT NULL,
    product_id integer NOT NULL,
    quantity numeric NOT NULL
);


--
-- TOC entry 228 (class 1259 OID 24815)
-- Name: sale_order_item_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.sale_order_item_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- TOC entry 5090 (class 0 OID 0)
-- Dependencies: 228
-- Name: sale_order_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.sale_order_item_id_seq OWNED BY public.sale_order_item.id;


--
-- TOC entry 4894 (class 2604 OID 24816)
-- Name: member id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member ALTER COLUMN id SET DEFAULT nextval('public.member_id_seq'::regclass);


--
-- TOC entry 4895 (class 2604 OID 24817)
-- Name: member_role id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_role ALTER COLUMN id SET DEFAULT nextval('public.member_role_id_seq'::regclass);


--
-- TOC entry 4896 (class 2604 OID 24818)
-- Name: product id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product ALTER COLUMN id SET DEFAULT nextval('public.product_id_seq'::regclass);


--
-- TOC entry 4899 (class 2604 OID 24819)
-- Name: sale_order id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_order ALTER COLUMN id SET DEFAULT nextval('public.sale_order_id_seq'::regclass);


--
-- TOC entry 4900 (class 2604 OID 24820)
-- Name: sale_order_item id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_order_item ALTER COLUMN id SET DEFAULT nextval('public.sale_order_item_id_seq'::regclass);


--
-- TOC entry 4924 (class 2606 OID 24898)
-- Name: comment comment_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comment
    ADD CONSTRAINT comment_pkey PRIMARY KEY (id);


--
-- TOC entry 4908 (class 2606 OID 24822)
-- Name: member member_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member
    ADD CONSTRAINT member_email_key UNIQUE (email);


--
-- TOC entry 4910 (class 2606 OID 24824)
-- Name: member member_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member
    ADD CONSTRAINT member_pkey PRIMARY KEY (id);


--
-- TOC entry 4914 (class 2606 OID 24826)
-- Name: member_role member_role_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member_role
    ADD CONSTRAINT member_role_pkey PRIMARY KEY (id);


--
-- TOC entry 4912 (class 2606 OID 24828)
-- Name: member member_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member
    ADD CONSTRAINT member_username_key UNIQUE (username);


--
-- TOC entry 4916 (class 2606 OID 24830)
-- Name: product product_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.product
    ADD CONSTRAINT product_pkey PRIMARY KEY (id);


--
-- TOC entry 4922 (class 2606 OID 24873)
-- Name: review review_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT review_pkey PRIMARY KEY (id);


--
-- TOC entry 4920 (class 2606 OID 24832)
-- Name: sale_order_item sale_order_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_order_item
    ADD CONSTRAINT sale_order_item_pkey PRIMARY KEY (id);


--
-- TOC entry 4918 (class 2606 OID 24834)
-- Name: sale_order sale_order_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_order
    ADD CONSTRAINT sale_order_pkey PRIMARY KEY (id);


--
-- TOC entry 4931 (class 2606 OID 24904)
-- Name: comment fk_comment_member; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comment
    ADD CONSTRAINT fk_comment_member FOREIGN KEY (member_id) REFERENCES public.member(id);


--
-- TOC entry 4932 (class 2606 OID 24909)
-- Name: comment fk_comment_parent; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comment
    ADD CONSTRAINT fk_comment_parent FOREIGN KEY (parent_comment_id) REFERENCES public.comment(id);


--
-- TOC entry 4933 (class 2606 OID 24899)
-- Name: comment fk_comment_review; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comment
    ADD CONSTRAINT fk_comment_review FOREIGN KEY (review_id) REFERENCES public.review(id);


--
-- TOC entry 4925 (class 2606 OID 24835)
-- Name: member fk_member_role_id; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.member
    ADD CONSTRAINT fk_member_role_id FOREIGN KEY (role) REFERENCES public.member_role(id);


--
-- TOC entry 4929 (class 2606 OID 24874)
-- Name: review fk_review_member; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT fk_review_member FOREIGN KEY (member_id) REFERENCES public.member(id);


--
-- TOC entry 4930 (class 2606 OID 24879)
-- Name: review fk_review_product; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review
    ADD CONSTRAINT fk_review_product FOREIGN KEY (product_id) REFERENCES public.product(id);


--
-- TOC entry 4927 (class 2606 OID 24840)
-- Name: sale_order_item fk_sale_order_item_product; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_order_item
    ADD CONSTRAINT fk_sale_order_item_product FOREIGN KEY (product_id) REFERENCES public.product(id);


--
-- TOC entry 4928 (class 2606 OID 24845)
-- Name: sale_order_item fk_sale_order_item_sale_order; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_order_item
    ADD CONSTRAINT fk_sale_order_item_sale_order FOREIGN KEY (sale_order_id) REFERENCES public.sale_order(id);


--
-- TOC entry 4926 (class 2606 OID 24850)
-- Name: sale_order fk_sale_order_member; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.sale_order
    ADD CONSTRAINT fk_sale_order_member FOREIGN KEY (member_id) REFERENCES public.member(id);


-- Completed on 2026-12-21 17:41:20

--
-- PostgreSQL database dump complete
--

\unrestrict dQflt5Z0QdAxX1kMlex8eraiH2SEf8ld9LhUI3R5NE3WeN4bYcHBjgZVclShdWg

