--
-- PostgreSQL database dump
--

\restrict aRUpNi5ZUvAv0lwkLg3zHOmqTXbV5c4hP3yRBAX0fAUcHGW8n24ZtdG4vFM4wqT

-- Dumped from database version 15.15
-- Dumped by pg_dump version 15.15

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

DROP INDEX IF EXISTS public.idx_translation_key;
DROP INDEX IF EXISTS public.idx_services_order;
DROP INDEX IF EXISTS public.idx_services_active;
DROP INDEX IF EXISTS public.idx_media_type;
DROP INDEX IF EXISTS public.idx_media_created;
DROP INDEX IF EXISTS public.idx_media_category;
DROP INDEX IF EXISTS public.idx_language_code;
DROP INDEX IF EXISTS public.idx_booking_status;
DROP INDEX IF EXISTS public.idx_booking_phone;
DROP INDEX IF EXISTS public.idx_booking_date;
DROP INDEX IF EXISTS public.idx_about_language;
ALTER TABLE IF EXISTS ONLY public.translations DROP CONSTRAINT IF EXISTS translations_pkey;
ALTER TABLE IF EXISTS ONLY public.translations DROP CONSTRAINT IF EXISTS translations_language_code_translation_key_key;
ALTER TABLE IF EXISTS ONLY public.site_settings DROP CONSTRAINT IF EXISTS site_settings_pkey;
ALTER TABLE IF EXISTS ONLY public.services DROP CONSTRAINT IF EXISTS services_pkey;
ALTER TABLE IF EXISTS ONLY public.media_files DROP CONSTRAINT IF EXISTS media_files_slot_name_key;
ALTER TABLE IF EXISTS ONLY public.media_files DROP CONSTRAINT IF EXISTS media_files_pkey;
ALTER TABLE IF EXISTS ONLY public.bookings DROP CONSTRAINT IF EXISTS bookings_pkey;
ALTER TABLE IF EXISTS ONLY public.admin_users DROP CONSTRAINT IF EXISTS admin_users_username_key;
ALTER TABLE IF EXISTS ONLY public.admin_users DROP CONSTRAINT IF EXISTS admin_users_pkey;
ALTER TABLE IF EXISTS ONLY public.about_content DROP CONSTRAINT IF EXISTS about_content_pkey;
ALTER TABLE IF EXISTS ONLY public.about_content DROP CONSTRAINT IF EXISTS about_content_language_code_key;
ALTER TABLE IF EXISTS public.translations ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.services ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.media_files ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.bookings ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.admin_users ALTER COLUMN id DROP DEFAULT;
ALTER TABLE IF EXISTS public.about_content ALTER COLUMN id DROP DEFAULT;
DROP SEQUENCE IF EXISTS public.translations_id_seq;
DROP TABLE IF EXISTS public.translations;
DROP TABLE IF EXISTS public.site_settings;
DROP SEQUENCE IF EXISTS public.services_id_seq;
DROP TABLE IF EXISTS public.services;
DROP SEQUENCE IF EXISTS public.media_files_id_seq;
DROP TABLE IF EXISTS public.media_files;
DROP SEQUENCE IF EXISTS public.bookings_id_seq;
DROP TABLE IF EXISTS public.bookings;
DROP SEQUENCE IF EXISTS public.admin_users_id_seq;
DROP TABLE IF EXISTS public.admin_users;
DROP SEQUENCE IF EXISTS public.about_content_id_seq;
DROP TABLE IF EXISTS public.about_content;
SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: about_content; Type: TABLE; Schema: public; Owner: thaimassage_user
--

CREATE TABLE public.about_content (
    id integer NOT NULL,
    language_code character varying(5) NOT NULL,
    content text NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.about_content OWNER TO thaimassage_user;

--
-- Name: about_content_id_seq; Type: SEQUENCE; Schema: public; Owner: thaimassage_user
--

CREATE SEQUENCE public.about_content_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.about_content_id_seq OWNER TO thaimassage_user;

--
-- Name: about_content_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: thaimassage_user
--

ALTER SEQUENCE public.about_content_id_seq OWNED BY public.about_content.id;


--
-- Name: admin_users; Type: TABLE; Schema: public; Owner: thaimassage_user
--

CREATE TABLE public.admin_users (
    id integer NOT NULL,
    username character varying(50) NOT NULL,
    password_hash character varying(255) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    last_login timestamp without time zone
);


ALTER TABLE public.admin_users OWNER TO thaimassage_user;

--
-- Name: admin_users_id_seq; Type: SEQUENCE; Schema: public; Owner: thaimassage_user
--

CREATE SEQUENCE public.admin_users_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.admin_users_id_seq OWNER TO thaimassage_user;

--
-- Name: admin_users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: thaimassage_user
--

ALTER SEQUENCE public.admin_users_id_seq OWNED BY public.admin_users.id;


--
-- Name: bookings; Type: TABLE; Schema: public; Owner: thaimassage_user
--

CREATE TABLE public.bookings (
    id integer NOT NULL,
    full_name character varying(255) NOT NULL,
    phone_number character varying(20) NOT NULL,
    service_type character varying(100) NOT NULL,
    booking_date date NOT NULL,
    booking_time time without time zone NOT NULL,
    notes text,
    status character varying(20) DEFAULT 'pending'::character varying,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.bookings OWNER TO thaimassage_user;

--
-- Name: bookings_id_seq; Type: SEQUENCE; Schema: public; Owner: thaimassage_user
--

CREATE SEQUENCE public.bookings_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.bookings_id_seq OWNER TO thaimassage_user;

--
-- Name: bookings_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: thaimassage_user
--

ALTER SEQUENCE public.bookings_id_seq OWNED BY public.bookings.id;


--
-- Name: media_files; Type: TABLE; Schema: public; Owner: thaimassage_user
--

CREATE TABLE public.media_files (
    id integer NOT NULL,
    filename character varying(255) NOT NULL,
    original_filename character varying(255) NOT NULL,
    file_path character varying(500) NOT NULL,
    file_url character varying(500) NOT NULL,
    file_type character varying(50) NOT NULL,
    mime_type character varying(100) NOT NULL,
    file_size bigint NOT NULL,
    category character varying(50),
    description text,
    uploaded_by character varying(50),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    slot_name character varying(100)
);


ALTER TABLE public.media_files OWNER TO thaimassage_user;

--
-- Name: media_files_id_seq; Type: SEQUENCE; Schema: public; Owner: thaimassage_user
--

CREATE SEQUENCE public.media_files_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.media_files_id_seq OWNER TO thaimassage_user;

--
-- Name: media_files_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: thaimassage_user
--

ALTER SEQUENCE public.media_files_id_seq OWNED BY public.media_files.id;


--
-- Name: services; Type: TABLE; Schema: public; Owner: thaimassage_user
--

CREATE TABLE public.services (
    id integer NOT NULL,
    title_th character varying(255) NOT NULL,
    title_en character varying(255),
    title_zh character varying(255),
    title_ko character varying(255),
    description_th text,
    description_en text,
    description_zh text,
    description_ko text,
    duration character varying(50),
    price numeric(10,2) NOT NULL,
    price_display character varying(50),
    promotion_price numeric(10,2),
    promotion_text character varying(255),
    is_popular boolean DEFAULT false,
    is_active boolean DEFAULT true,
    image_slot character varying(100),
    sort_order integer DEFAULT 0,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    title_ja character varying(255),
    description_ja text
);


ALTER TABLE public.services OWNER TO thaimassage_user;

--
-- Name: services_id_seq; Type: SEQUENCE; Schema: public; Owner: thaimassage_user
--

CREATE SEQUENCE public.services_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.services_id_seq OWNER TO thaimassage_user;

--
-- Name: services_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: thaimassage_user
--

ALTER SEQUENCE public.services_id_seq OWNED BY public.services.id;


--
-- Name: site_settings; Type: TABLE; Schema: public; Owner: thaimassage_user
--

CREATE TABLE public.site_settings (
    setting_key character varying(100) NOT NULL,
    setting_value text,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.site_settings OWNER TO thaimassage_user;

--
-- Name: translations; Type: TABLE; Schema: public; Owner: thaimassage_user
--

CREATE TABLE public.translations (
    id integer NOT NULL,
    language_code character varying(5) NOT NULL,
    translation_key character varying(100) NOT NULL,
    translation_value text NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    qr_code_line text,
    qr_code_wechat text
);


ALTER TABLE public.translations OWNER TO thaimassage_user;

--
-- Name: translations_id_seq; Type: SEQUENCE; Schema: public; Owner: thaimassage_user
--

CREATE SEQUENCE public.translations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER TABLE public.translations_id_seq OWNER TO thaimassage_user;

--
-- Name: translations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: thaimassage_user
--

ALTER SEQUENCE public.translations_id_seq OWNED BY public.translations.id;


--
-- Name: about_content id; Type: DEFAULT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.about_content ALTER COLUMN id SET DEFAULT nextval('public.about_content_id_seq'::regclass);


--
-- Name: admin_users id; Type: DEFAULT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.admin_users ALTER COLUMN id SET DEFAULT nextval('public.admin_users_id_seq'::regclass);


--
-- Name: bookings id; Type: DEFAULT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.bookings ALTER COLUMN id SET DEFAULT nextval('public.bookings_id_seq'::regclass);


--
-- Name: media_files id; Type: DEFAULT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.media_files ALTER COLUMN id SET DEFAULT nextval('public.media_files_id_seq'::regclass);


--
-- Name: services id; Type: DEFAULT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.services ALTER COLUMN id SET DEFAULT nextval('public.services_id_seq'::regclass);


--
-- Name: translations id; Type: DEFAULT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.translations ALTER COLUMN id SET DEFAULT nextval('public.translations_id_seq'::regclass);


--
-- Data for Name: about_content; Type: TABLE DATA; Schema: public; Owner: thaimassage_user
--

COPY public.about_content (id, language_code, content, created_at, updated_at) FROM stdin;
11	th	<h1>ร้านนวดพอใจ</h1>\n<p>ร้านนวดแผนไทยที่มีประสบการณ์ยาวนานกว่า 30 ปี เราสืบทอดเทคนิคการนวดแผนไทยแบบดั้งเดิมและพัฒนาเทคนิคการนวดอย่างต่อเนื่อง เพื่อมอบประสบการณ์การนวดที่ดีที่สุดให้กับลูกค้า</p>\n\n<h2>สถานที่ ผลิตภัณฑ์ และ บริการนวดของเรา</h2>\n<p>ร้านของเราตกแต่งอย่างสวยงามในสไตล์ไทย ผสมผสานกลิ่นหอมของสมุนไพรไทย เพื่อให้ลูกค้ารู้สึกผ่อนคลายและสบายตลอดการบำบัด เราใส่ใจในทุกรายละเอียดของการบริการ เพื่อมอบประสบการณ์ที่ดีที่สุดให้กับลูกค้า เราใช้เครื่องมือที่สะอาดปลอดภัย รวมถึงผลิตภัณฑ์จากธรรมชาติคุณภาพสูง มีบริการนวดที่หลากหลายเพื่อตอบสนองความต้องการที่หลากหลายของลูกค้า ได้แก่</p>\n\n<ul>\n  <li><strong>นวดไทยคลาสสิก:</strong> เน้นการกดจุดตามแนวเส้นพลังงานเพื่อปรับสมดุลร่างกาย</li>\n  <li><strong>นวดน้ำมันไทย:</strong> นวดผ่อนคลายด้วยน้ำมันหอมระเหยเพื่อบรรเทาอาการปวดเมื่อย</li>\n  <li><strong>นวดเท้าไทย:</strong> กระตุ้นการไหลเวียนโลหิตและผ่อนคลายกล้ามเนื้อบริเวณเท้าและน่อง</li>\n</ul>	2025-12-06 15:21:58.739072	2025-12-06 16:55:10.03016
13	zh	<h1>满意按摩 (Porjai Massage)</h1>\n<p>本店是一家拥有超过 30 年经验的泰式按摩店。我们传承了传统的泰式按摩技术，并不断创新和发展，致力于为顾客提供最佳的按摩体验。</p>\n\n<h2>我们的环境、产品及按摩服务</h2>\n<p>本店以泰式风格装修，环境优美，融入了泰国草药的芬芳，让顾客在整个理疗过程中感到放松和舒适。我们关注服务中的每一个细节，力求提供最好的体验。我们使用清洁安全的操作工具，以及高品质的天然产品。我们提供多种按摩服务，以满足顾客的不同需求，包括：</p>\n\n<ul>\n  <li><strong>泰式经典按摩：</strong> 注重沿着能量线进行穴位按压，以平衡身体。</li>\n  <li><strong>泰式精油按摩：</strong> 使用香薰精油进行放松按摩，以缓解疼痛和疲劳。</li>\n  <li><strong>泰式足部按摩：</strong> 刺激血液循环，放松足部和小腿肌肉。</li>\n</ul>	2025-12-06 15:21:58.742716	2025-12-06 16:55:10.033567
12	en	<h1>Porjai Massage</h1>\n<p>A Thai massage parlor with over 30 years of experience. We inherit traditional Thai massage techniques and continuously develop our methods to deliver the best possible massage experience to our customers.</p>\n\n<h2>Our Location, Products, and Massage Services</h2>\n<p>Our parlor is beautifully decorated in Thai style, blending in the aromas of Thai herbs to ensure customers feel relaxed and comfortable throughout the treatment. We pay attention to every detail of our service to provide the best experience. We use clean and safe tools, as well as high-quality natural products. We offer a variety of massage services to meet the diverse needs of our customers, including:</p>\n\n<ul>\n  <li><strong>Classic Thai Massage:</strong> Focuses on acupressure along energy lines to balance the body.</li>\n  <li><strong>Thai Oil Massage:</strong> Relaxing massage with essential oils to relieve aches and pains.</li>\n  <li><strong>Thai Foot Massage:</strong> Stimulates blood circulation and relaxes muscles in the feet and calves.</li>\n</ul>	2025-12-06 15:21:58.741494	2025-12-06 16:55:10.032723
15	ja	<h1>ポルジャイ・マッサージ (Porjai Massage)</h1>\n<p>30年以上の経験を持つタイ古式マッサージ店です。私たちは伝統的なタイマッサージ技術を継承し、常により良いマッサージ体験をお客様に提供するため、技術を継続的に発展させています。</p>\n\n<h2>施設、製品、そしてマッサージサービス</h2>\n<p>当店はタイスタイルで美しく装飾されており、タイハーブの香りがブレンドされ、お客様がトリートメントを通してリラックスし、心地よく過ごせるように配慮されています。私たちは最高の体験を提供するため、サービスの細部にまで気を配っています。清潔で安全なツールと、高品質の天然製品を使用しています。お客様の多様なニーズに応えるため、以下のような様々なマッサージサービスを提供しています：</p>\n\n<ul>\n  <li><strong>タイ式クラシックマッサージ：</strong> エネルギーラインに沿った指圧に重点を置き、体のバランスを整えます。</li>\n  <li><strong>タイ式オイルマッサージ：</strong> アロマエッセンシャルオイルを用いたリラックスマッサージで、痛みや凝りを和らげます。</li>\n  <li><strong>タイ式フットマッサージ：</strong> 血液循環を促し、足とふくらはぎの筋肉を弛緩させます。</li>\n</ul>	2025-12-06 15:21:58.745762	2025-12-06 16:55:10.035252
14	ko	<h1>포짜이 마사지 (Porjai Massage)</h1>\n<p>30년 이상의 경험을 가진 태국 전통 마사지 샵입니다. 우리는 전통 태국 마사지 기술을 계승하고 지속적으로 발전시켜 고객에게 최고의 마사지 경험을 제공하기 위해 노력합니다.</p>\n\n<h2>시설, 제품 및 마사지 서비스</h2>\n<p>저희 샵은 태국 스타일로 아름답게 꾸며져 있으며, 태국 허브 향을 블렌딩하여 고객이 트리트먼트 내내 편안하고 안락함을 느낄 수 있도록 합니다. 우리는 최고의 경험을 제공하기 위해 서비스의 모든 세부 사항에 신경을 씁니다. 우리는 깨끗하고 안전한 도구와 고품질의 천연 제품을 사용합니다. 고객의 다양한 요구를 충족시키기 위해 다음과 같은 다양한 마사지 서비스를 제공합니다:</p>\n\n<ul>\n  <li><strong>클래식 타이 마사지 (Classic Thai Massage):</strong> 에너지 라인을 따라 지압하여 신체의 균형을 맞추는 데 중점을 둡니다.</li>\n  <li><strong>타이 오일 마사지 (Thai Oil Massage):</strong> 아로마 에센셜 오일을 사용하여 통증과 피로를 완화하는 편안한 마사지입니다.</li>\n  <li><strong>타이 발 마사지 (Thai Foot Massage):</strong> 혈액 순환을 촉진하고 발과 종아리 근육을 이완시킵니다.</li>\n</ul>	2025-12-06 15:21:58.744216	2025-12-06 16:55:10.034466
\.


--
-- Data for Name: admin_users; Type: TABLE DATA; Schema: public; Owner: thaimassage_user
--

COPY public.admin_users (id, username, password_hash, created_at, last_login) FROM stdin;
1	admin	$2a$10$k5k/bVafD.kFWEu7rppMuufP20JkmDQ7s4fFcccsrFdCTJqWUSAO.	2025-12-06 03:37:45.506828	2025-12-07 14:08:06.841798
\.


--
-- Data for Name: bookings; Type: TABLE DATA; Schema: public; Owner: thaimassage_user
--

COPY public.bookings (id, full_name, phone_number, service_type, booking_date, booking_time, notes, status, created_at, updated_at) FROM stdin;
1	นพรัตน์	0811654411	นวดน้ำมันอโรมา	2025-12-08	11:31:00	3 คน	pending	2025-12-07 04:31:54.01044	2025-12-07 04:31:54.01044
\.


--
-- Data for Name: media_files; Type: TABLE DATA; Schema: public; Owner: thaimassage_user
--

COPY public.media_files (id, filename, original_filename, file_path, file_url, file_type, mime_type, file_size, category, description, uploaded_by, created_at, updated_at, slot_name) FROM stdin;
7	media-1765003120305-310418875.png	LINE QR Code	/app/uploads/media/media-1765003120305-310418875.png	/uploads/media/media-1765003120305-310418875.png	png	image/png	42377	QR Code	Line iam_nun	admin	2025-12-06 06:38:40.316145	2025-12-06 06:38:40.316145	qr_line
8	media-1765003142252-695263586.png	WeChat QR Code	/app/uploads/media/media-1765003142252-695263586.png	/uploads/media/media-1765003142252-695263586.png	png	image/png	166617	QR Code	QR Code WeChat	admin	2025-12-06 06:39:02.263468	2025-12-06 06:39:02.263468	qr_wechat
9	media-1765003167948-354117589.png	Default Icon	/app/uploads/media/media-1765003167948-354117589.png	/uploads/media/media-1765003167948-354117589.png	png	image/png	14417	Icon	icon พนักงานนวด	admin	2025-12-06 06:39:27.957337	2025-12-06 06:39:27.957337	\N
10	media-1765003224677-18761627.jpg	Shop Logo	/app/uploads/media/media-1765003224677-18761627.jpg	/uploads/media/media-1765003224677-18761627.jpg	jpg	image/jpeg	14887	Logo	Logo	admin	2025-12-06 06:40:24.686321	2025-12-06 07:10:19.683227	logo
5	media-1765002703910-765671991.jpg	คอบ่าไหล่	/app/uploads/media/media-1765002703910-765671991.jpg	/uploads/media/media-1765002703910-765671991.jpg	jpg	image/jpeg	459538	Service	นวดคอบ่าไหล่	admin	2025-12-06 06:31:43.922037	2025-12-06 08:19:10.274782	service_4
4	media-1765002689324-93615026.jpg	Oil Massage	/app/uploads/media/media-1765002689324-93615026.jpg	/uploads/media/media-1765002689324-93615026.jpg	jpg	image/jpeg	406818	Service	นวดน้ำมัน	admin	2025-12-06 06:31:29.338654	2025-12-06 08:19:25.03329	service_5
1	media-1765002367907-522476891.jpg	Foot Massage	/app/uploads/media/media-1765002367907-522476891.jpg	/uploads/media/media-1765002367907-522476891.jpg	jpg	image/jpeg	407055	Service	นวดเท้า	admin	2025-12-06 06:26:07.922465	2025-12-06 08:21:11.468295	service_3
6	media-1765002732773-29844025.jpg	Aroma Massage	/app/uploads/media/media-1765002732773-29844025.jpg	/uploads/media/media-1765002732773-29844025.jpg	jpg	image/jpeg	356929	Service	นวดอโลม่า	admin	2025-12-06 06:32:12.783494	2025-12-06 18:00:40.008364	service_6
2	media-1765002651484-208372854.jpg	Thail Massage	/app/uploads/media/media-1765002651484-208372854.jpg	/uploads/media/media-1765002651484-208372854.jpg	jpg	image/jpeg	532928	Service	นวดไทย	admin	2025-12-06 06:30:51.497467	2025-12-06 18:01:56.888303	service_2
11	media-1765006527890-496424399.jpg	DSC4841-scaled-1.jpg	/app/uploads/media/media-1765006527890-496424399.jpg	/uploads/media/media-1765006527890-496424399.jpg	jpg	image/jpeg	859751	Gallery	หน้าปก	admin	2025-12-06 07:35:27.912446	2025-12-06 18:16:22.349158	hero_background
16	media-1765099955974-710856507.jpg	DSC4838-scaled.jpg	/app/uploads/media/media-1765099955974-710856507.jpg	/uploads/media/media-1765099955974-710856507.jpg	jpg	image/jpeg	624341	Gallery	สไลด์	admin	2025-12-07 09:32:35.98672	2025-12-07 10:18:15.974094	about_gallery_1
15	media-1765099933645-184145786.jpg	DSC4834-scaled.jpg	/app/uploads/media/media-1765099933645-184145786.jpg	/uploads/media/media-1765099933645-184145786.jpg	jpg	image/jpeg	702942	Gallery	สไลด์	admin	2025-12-07 09:32:13.659267	2025-12-07 10:18:21.819252	about_gallery_2
14	media-1765099910754-56648879.jpg	DSC4826-scaled.jpg	/app/uploads/media/media-1765099910754-56648879.jpg	/uploads/media/media-1765099910754-56648879.jpg	jpg	image/jpeg	637384	Gallery	สไลด์	admin	2025-12-07 09:31:50.766852	2025-12-07 10:18:28.824375	about_gallery_3
13	media-1765099862156-930875020.jpg	DSC4815-scaled-1.jpg	/app/uploads/media/media-1765099862156-930875020.jpg	/uploads/media/media-1765099862156-930875020.jpg	jpg	image/jpeg	612212	Gallery	สไลด์	admin	2025-12-07 09:31:02.174448	2025-12-07 10:18:33.7878	about_gallery_4
3	media-1765002670600-887476126.jpg	Thai Herbal Compress Massage	/app/uploads/media/media-1765002670600-887476126.jpg	/uploads/media/media-1765002670600-887476126.jpg	jpg	image/jpeg	464100	Service	นวดประคบ	admin	2025-12-06 06:31:10.612665	2025-12-06 18:01:35.947828	\N
12	media-1765006843533-988252338.jpg	M07-FEB24-AW-Blog-002-1.jpg	/app/uploads/media/media-1765006843533-988252338.jpg	/uploads/media/media-1765006843533-988252338.jpg	jpg	image/jpeg	80014	Gallery	บริการของเรา	admin	2025-12-06 07:40:43.542639	2025-12-07 09:50:28.484207	\N
17	media-1765116528372-534122266.jpg	DSC4837-scaled.jpg	/app/uploads/media/media-1765116528372-534122266.jpg	/uploads/media/media-1765116528372-534122266.jpg	jpg	image/jpeg	518767	Gallery	สไลด์	admin	2025-12-07 14:08:48.386968	2025-12-07 14:09:25.703884	about_gallery_5
\.


--
-- Data for Name: services; Type: TABLE DATA; Schema: public; Owner: thaimassage_user
--

COPY public.services (id, title_th, title_en, title_zh, title_ko, description_th, description_en, description_zh, description_ko, duration, price, price_display, promotion_price, promotion_text, is_popular, is_active, image_slot, sort_order, created_at, updated_at, title_ja, description_ja) FROM stdin;
7	นวดน้ำมัน	Oil Massage	精油按摩	오일 마사지	การนวดน้ำมันแบบไทยโบราณผสมผสานเทคนิคการนวดแผนไทยโบราณเข้ากับน้ำมันหอมระเหย ซึ่งประกอบด้วยการยืดกล้ามเนื้ออย่างอ่อนโยน การนวดเนื้อเยื่อส่วนลึก และการใช้น้ำมันบำรุงผิวและส่งเสริมการผ่อนคลาย การนวดประเภทนี้มักใช้เพื่อคลายความตึงเครียดของกล้ามเนื้อ ปรับปรุงการไหลเวียนโลหิต และให้ความรู้สึกสงบ	Traditional Thai oil massage combines the techniques of traditional Thai massage with aromatic oils. It involves gentle stretching, deep tissue work, and the use of oils to nourish the skin and promote relaxation. This type of massage is often used to relieve muscle tension, improve circulation, and provide a sense of tranquility.	传统泰式油按摩结合了传统泰式按摩的技巧和芳香精油。它包括轻柔的拉伸、深层组织按摩，以及使用精油滋养肌肤、促进放松。这种按摩常用于缓解肌肉紧张、促进血液循环，并带来宁静祥和之感。	태국 전통 오일 마사지는 태국 전통 마사지 기법과 아로마 오일을 결합한 마사지입니다. 부드러운 스트레칭, 심부 조직 마사지, 그리고 피부에 영양을 공급하고 이완을 촉진하는 오일을 사용합니다. 이러한 마사지는 근육 긴장을 완화하고 혈액 순환을 개선하며 평온함을 선사하는 데 자주 사용됩니다.	60/90/120 min	400.00	400+	\N	\N	t	t	service_5	3	2025-12-06 08:04:42.573833	2025-12-06 12:55:46.025688	オイルマッサージ	タイ古式オイルマッサージは、タイ古式マッサージのテクニックとアロマオイルを組み合わせたものです。穏やかなストレッチ、深部組織のマッサージ、そして肌に栄養を与えリラクゼーションを促すオイルの使用が含まれます。このタイプのマッサージは、筋肉の緊張を和らげ、血行を促進し、安らぎを与えるためによく用いられます。
5	นวดน้ำมันอโรมา	Aroma Oil Massage	香薰精油按摩	아로마 오일 마사지	การนวดอโรมาเธอราพีผสานคุณประโยชน์ด้านการบำบัดของการนวดเข้ากับคุณสมบัติการบำบัดของน้ำมันหอมระเหย น้ำมันเหล่านี้สกัดจากพืชและมีคุณสมบัติบำบัดหลากหลายที่ช่วยส่งเสริมการผ่อนคลาย ลดความเครียด และเสริมสร้างสุขภาพโดยรวม	Aromatherapy massage combines the therapeutic benefits of massage with the healing properties of essential oils. These oils are extracted from plants and have various therapeutic properties that can promote relaxation, reduce stress, and improve overall well-being.	芳香按摩疗法结合了按摩的治疗功效和精油的疗愈特性。这些精油提取自植物，具有多种治疗功效，可以促进放松、减轻压力并改善整体健康状况。	아로마테라피 마사지는 마사지의 치료적 효과와 에센셜 오일의 치유력을 결합한 것입니다. 식물에서 추출한 에센셜 오일은 이완을 촉진하고 스트레스를 줄이며 전반적인 웰빙을 향상시키는 다양한 치료적 효능을 가지고 있습니다.	60/90/120 min	500.00	500+	\N	\N	f	t	service_6	5	2025-12-06 07:53:37.437252	2025-12-06 08:51:09.09436	アロマオイルマッサージ	アロマセラピーマッサージは、マッサージの治癒効果とエッセンシャルオイルの治癒特性を組み合わせたものです。植物から抽出されたこれらのオイルには、リラックス効果、ストレス軽減、そして全体的な健康状態の改善など、様々な治癒特性があります。
6	นวดเท้า	Foot Massage	足部按摩	발 마사지	การนวดเท้าเป็นเทคนิคการบำบัดรักษาที่ใช้การกดจุดเฉพาะจุดบนเท้า เชื่อกันว่าการนวดเท้าจะช่วยกระตุ้นอวัยวะและระบบต่างๆ ในร่างกาย ส่งเสริมการผ่อนคลาย ลดความเครียด และปรับปรุงสุขภาพโดยรวม เทคนิคการนวดประกอบด้วยการถู นวดคลึง และกดที่ฝ่าเท้าและหลังเท้า	Foot massage is a therapeutic technique involving applying pressure to specific points on the feet. It’s believed to stimulate various organs and systems in the body, promoting relaxation, reducing stress, and improving overall well-being. Techniques include rubbing, kneading, and pressing on the soles and tops of the feet.	足部按摩是一种通过按压足部特定穴位来达到治疗效果的疗法。人们认为它可以刺激身体的各个器官和系统，促进放松、减轻压力并改善整体健康状况。按摩手法包括揉捏、按压足底和足背。	발 마사지는 발의 특정 부위에 압력을 가하는 치료 기법입니다. 신체의 다양한 장기와 시스템을 자극하여 이완을 촉진하고 스트레스를 줄이며 전반적인 웰빙을 향상시키는 것으로 알려져 있습니다. 발바닥과 발등을 문지르고, 주무르고, 누르는 기법 등이 있습니다.	60/90/120 min	300.00	300+	280.00	ลดราคาพิเศษ!! เฉพาะวันนี้	t	t	service_3	2	2025-12-06 07:53:37.437252	2025-12-07 05:14:20.061682	フットマッサージ	フットマッサージは、足の特定のツボに圧力を加える治療法です。体内の様々な臓器や器官系を刺激し、リラクゼーションを促進し、ストレスを軽減し、全体的な健康状態を改善すると考えられています。足の裏や甲をこすったり、揉んだり、押したりするテクニックがあります。
9	นวดประคบสมุนไพรไทย	Thai Herbal Compress Massage	泰式草药热敷按摩	타이 허브 컴프레스 마사지	การนวดประคบสมุนไพรไทยเป็นเทคนิคการรักษาแบบไทยโบราณที่ใช้ลูกประคบสมุนไพรร้อนในการนวดตัว โดยทั่วไปลูกประคบจะทำจากผ้าฝ้ายที่ห่อด้วยสมุนไพรหอมหลายชนิด เช่น ตะไคร้ ขมิ้น และใบมะกรูด เชื่อกันว่าสมุนไพรเหล่านี้มีสรรพคุณทางยา ช่วยคลายความตึงเครียดของกล้ามเนื้อ ลดการอักเสบ และส่งเสริมการผ่อนคลาย	Thai herbal compress massage is a traditional Thai healing technique that involves using heated herbal compresses to massage the body. The compresses are typically made of cotton cloth filled with a blend of aromatic herbs such as lemongrass, turmeric, and kaffir lime leaves. These herbs are believed to have therapeutic properties that can help to relieve muscle tension, reduce inflammation, and promote relaxation.	泰式草药热敷按摩是一种传统的泰式疗法，使用加热的草药包进行按摩。这些草药包通常由棉布制成，内含混合的芳香草药，例如柠檬草、姜黄和青柠叶。人们认为这些草药具有疗效，可以帮助缓解肌肉紧张、减轻炎症并促进放松。	타이 허브 컴프레스 마사지는 따뜻한 허브를 사용하여 몸을 마사지하는 태국 전통 치유 기법입니다. 이 컴프레스는 일반적으로 레몬그라스, 강황, 카피르 라임 잎과 같은 향긋한 허브를 혼합하여 채운 면 천으로 만들어집니다. 이러한 허브는 근육 긴장을 완화하고 염증을 줄이며 이완을 촉진하는 치료 효과가 있는 것으로 알려져 있습니다.	90	750.00	750	\N	\N	f	t	service_7	6	2025-12-06 08:27:21.188249	2025-12-06 08:52:03.29768	タイハーブコンプレッスマッサージ	タイハーブコンプレッションマッサージは、温めたハーブコンプレッションを用いて体をマッサージする、タイの伝統的なヒーリングテクニックです。コンプレッションは通常、レモングラス、ターメリック、カフィアライムの葉などの芳香ハーブをブレンドした綿布で作られています。これらのハーブには、筋肉の緊張を和らげ、炎症を抑え、リラックス効果を高める効果があると考えられています。
8	นวดคอ บ่า ไหล่	Neck, Shoulder, and Back Massage	颈肩背部按摩	목, 어깨, 등 마사지	การนวดคอ ไหล่ และหลัง เป็นเทคนิคการบำบัดที่เน้นที่ส่วนบนของร่างกายเพื่อบรรเทาความตึงเครียด ลดอาการปวด และส่งเสริมการผ่อนคลาย โดยใช้วิธีกดลงบนกล้ามเนื้อและเนื้อเยื่ออ่อนในบริเวณดังกล่าวด้วยเทคนิคต่างๆ เช่น การนวด การนวดกดจุด และการยืด	A neck, shoulder, and back massage is a therapeutic technique that focuses on the upper body to relieve tension, reduce pain, and promote relaxation. It involves applying pressure to the muscles and soft tissues in these areas using various techniques such as kneading, rubbing, and stretching.	颈肩背部按摩是一种针对上半身的理疗技术，旨在缓解紧张、减轻疼痛并促进放松。它通过揉捏、摩擦和拉伸等多种手法，对这些部位的肌肉和软组织施加压力。	목, 어깨, 등 마사지는 상체에 집중하여 긴장을 완화하고 통증을 줄이며 이완을 촉진하는 치료 기법입니다. 주무르기, 문지르기, 스트레칭 등 다양한 기법을 사용하여 해당 부위의 근육과 연조직에 압력을 가하는 것을 포함합니다.	60/90/120 min	350.00	350+	\N	\N	f	t	service_4	4	2025-12-06 08:24:28.926904	2025-12-06 12:56:25.259158	首、肩、背中のマッサージ	首、肩、背中のマッサージは、上半身に重点を置き、緊張を和らげ、痛みを軽減し、リラクゼーションを促進する治療技術です。揉む、擦る、伸ばすといった様々なテクニックを用いて、これらの部位の筋肉や軟部組織に圧力を加えます。
4	นวดแผนไทย	Thai Massage	泰式按摩	타이 마사지	การนวดแผนไทยเป็นศาสตร์การบำบัดอันเป็นเอกลักษณ์ที่ผสมผสานการกดจุด โยคะ และการยืดกล้ามเนื้ออย่างอ่อนโยน การนวดจะทำบนเสื่อโดยไม่ใช้น้ำมัน และใช้วิธีกดจุดเฉพาะจุดบนร่างกายโดยใช้มือ เท้า ข้อศอก และเข่า ศาสตร์โบราณนี้มีจุดมุ่งหมายเพื่อส่งเสริมการผ่อนคลาย คลายความตึงเครียดของกล้ามเนื้อ และเสริมสร้างสุขภาพโดยรวม	Traditional Thai massage is a unique healing art that combines acupressure, assisted yoga, and gentle stretching. It’s performed on a floor mat without the use of oils, and involves applying pressure to specific points on the body using hands, feet, elbows, and knees. This ancient practice aims to promote relaxation, relieve muscle tension, and improve overall well-being.	传统泰式按摩是一种独特的疗愈艺术，它融合了指压、辅助瑜伽和轻柔的拉伸。按摩师在铺着地垫的地面上进行按摩，不使用精油，而是运用双手、双脚、肘部和膝盖按压身体的特定穴位。这种古老的疗法旨在促进放松、缓解肌肉紧张并改善整体健康状况。	태국 전통 마사지는 지압, 보조 요가, 그리고 부드러운 스트레칭을 결합한 독특한 치유 예술입니다. 오일을 사용하지 않고 바닥 매트 위에서 손, 발, 팔꿈치, 무릎을 사용하여 신체의 특정 부위에 압력을 가하는 방식으로 진행됩니다. 이 고대 수련법은 이완을 촉진하고, 근육 긴장을 완화하며, 전반적인 웰빙을 향상시키는 것을 목표로 합니다.	60/90/120 min	300.00	300+	280.00	ลดราคาพิเศษ!! เฉพาะวันนี้	t	t	service_2	1	2025-12-06 07:53:37.437252	2025-12-07 05:14:15.432018	タイ古式マッサージ	タイ古式マッサージは、指圧、ヨガ、そして穏やかなストレッチを組み合わせた独自のヒーリングアートです。オイルを使わず、マットの上で手、足、肘、膝を使って体の特定のポイントを圧迫しながら施術されます。この古代の施術は、リラクゼーションを促進し、筋肉の緊張を和らげ、全体的な健康状態を改善することを目的としています。
\.


--
-- Data for Name: site_settings; Type: TABLE DATA; Schema: public; Owner: thaimassage_user
--

COPY public.site_settings (setting_key, setting_value, updated_at) FROM stdin;
google_map_link	https://www.google.com/maps/embed?pb=!1m18!1m12!1m3!1d3776.8!2d98.9661645!3d18.7990648!2m3!1f0!2f0!3f0!3m2!1i1024!2i768!4f13.1!3m3!1m2!1s0x30da3b00c1039087:0xdd956b1f6cfb74b8!2sPorjai+Massage!5e0!3m2!1sth!2sth!4v1	2025-12-06 07:21:12.425361
social_facebook_enabled	true	2025-12-07 04:52:30.590307
social_facebook_url	https://www.facebook.com/PorjaiMassageCNX	2025-12-07 04:52:30.596995
social_instagram_enabled	false	2025-12-07 04:52:30.60065
social_instagram_url		2025-12-07 04:52:30.604167
social_line_enabled	false	2025-12-07 04:52:30.607502
social_line_url		2025-12-07 04:52:30.611556
social_wechat_enabled	false	2025-12-07 04:52:30.615473
social_wechat_url		2025-12-07 04:52:30.620112
social_douyin_enabled	false	2025-12-07 04:52:30.624569
social_douyin_url		2025-12-07 04:52:30.631289
social_whatsapp_enabled	false	2025-12-07 04:52:30.635521
social_whatsapp_url		2025-12-07 04:52:30.639578
social_youtube_enabled	false	2025-12-07 04:52:30.644783
social_youtube_url		2025-12-07 04:52:30.648579
\.


--
-- Data for Name: translations; Type: TABLE DATA; Schema: public; Owner: thaimassage_user
--

COPY public.translations (id, language_code, translation_key, translation_value, created_at, updated_at, qr_code_line, qr_code_wechat) FROM stdin;
1	th	nav_subtitle	นวดแผนไทยเพื่อสุขภาพ	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
2	th	nav_home	หน้าแรก	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
3	th	nav_about	เกี่ยวกับเรา	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
4	th	nav_services	บริการ	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
5	th	nav_book	จองคิวทันที	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
6	th	hero_subtitle	The Art of Relaxation	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
7	th	hero_title	คืนความสมดุลให้ร่างกาย<br>ด้วยศาสตร์การนวดไทย	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
8	th	hero_desc	สัมผัสประสบการณ์ความผ่อนคลายเหนือระดับ ท่ามกลางบรรยากาศที่เงียบสงบและการบริการที่ใส่ใจในทุกรายละเอียด	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
9	th	btn_book_online	จองคิวออนไลน์	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
10	th	btn_view_packages	ดูแพ็กเกจราคา	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
11	th	about_header	เกี่ยวกับเรา	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
12	th	about_content	เรามุ่งมั่นที่จะสืบสานภูมิปัญญาการนวดแผนไทย ผสมผสานกับการบริการแบบสปาสมัยใหม่ เพื่อให้ลูกค้าทุกท่านได้รับการพักผ่อนอย่างแท้จริง ทีมงาน therapist ของเราทุกคนผ่านการอบรมและมีใบรับรองมาตรฐานวิชาชีพ	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
13	th	about_point_1	Therapist มีใบรับรองกระทรวงสาธารณสุข	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
14	th	about_point_2	ใช้ผลิตภัณฑ์สมุนไพรออร์แกนิก 100%	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
15	th	about_point_3	สะอาด ปลอดภัย มาตรฐาน SHA Plus+	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
16	th	service_header	บริการของเรา	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
17	th	service_title	แพ็กเกจแนะนำ	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
18	th	svc_1_title	นวดแผนไทยตำรับหลวง	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
19	th	badge_popular	ยอดนิยม	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
20	th	svc_1_desc	ช่วยคลายกล้ามเนื้อ บรรเทาอาการปวดเมื่อย ปรับสมดุลธาตุในร่างกาย ด้วยเทคนิคการกดจุดและยืดเหยียด	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
21	th	unit_mins	นาที	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
22	th	svc_2_title	นวดน้ำมันอโรมา	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
23	th	svc_2_desc	ผ่อนคลายความเครียดด้วยกลิ่นหอมบำบัด พร้อมท่านวดที่นุ่มนวล ช่วยให้ผิวพรรณชุ่มชื่นและหลับสบาย	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
24	th	svc_3_title	นวดเท้าเพื่อสุขภาพ	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
25	th	svc_3_desc	กระตุ้นการไหลเวียนโลหิตและระบบประสาทผ่านจุดสะท้อนฝ่าเท้า ช่วยลดความเมื่อยล้าจากการเดินหรือยืนนานๆ	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
26	th	btn_all_services	ดูบริการทั้งหมด	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
27	th	contact_header	ติดต่อจองคิว	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
28	th	contact_title	แวะมาผ่อนคลายกับเรา	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
29	th	lbl_address	ที่อยู่	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
31	th	lbl_phone	เบอร์โทรศัพท์	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
35	th	form_title	ฟอร์มจองคิวออนไลน์	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
36	th	form_name	ชื่อ-นามสกุล	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
37	th	form_phone	เบอร์โทรศัพท์	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
38	th	form_service	บริการที่สนใจ	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
39	th	opt_select	เลือกบริการ...	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
40	th	form_date	วันที่ต้องการ	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
41	th	form_time	เวลา	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
42	th	form_note	หมายเหตุเพิ่มเติม	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
43	th	btn_confirm_booking	ยืนยันการจอง	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
44	th	footer_desc	ร้านนวดแผนไทยเพื่อสุขภาพที่ใส่ใจในทุกรายละเอียด เพื่อให้คุณได้สัมผัสกับการพักผ่อนที่แท้จริง	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
45	th	footer_links	ลิงก์ด่วน	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
46	th	footer_news	รับข่าวสารโปรโมชั่น	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
47	th	footer_news_desc	สมัครรับข่าวสารเพื่อไม่พลาดส่วนลดพิเศษประจำเดือน	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
48	th	btn_send	ส่ง	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
49	th	booking_success	จองคิวสำเร็จ! เราจะติดต่อกลับไปในเร็วๆ นี้	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
50	th	booking_error	เกิดข้อผิดพลาด กรุณาลองใหม่อีกครั้ง	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
51	th	booking_loading	กำลังส่งข้อมูล...	2025-12-06 03:37:45.509531	2025-12-06 03:37:45.509531	\N	\N
52	en	nav_subtitle	THAI MASSAGE	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
53	en	nav_home	Home	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
54	en	nav_about	About	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
55	en	nav_services	Services	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
30	th	txt_address	3/10 ถนนสุขเกษม ตำบลสุเทพ อำเภอเมืองเชียงใหม่ จังหวัดเชียงใหม่ 50200	2025-12-06 03:37:45.509531	2025-12-06 18:15:47.068234	\N	\N
33	th	txt_line	iam_num	2025-12-06 03:37:45.509531	2025-12-06 18:15:47.078981	\N	\N
56	en	nav_book	Book Now	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
57	en	hero_subtitle	The Art of Relaxation	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
58	en	hero_title	Restore Body Balance<br>with Authentic Thai Massage	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
144	zh	form_note	备注	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
59	en	hero_desc	Experience superior relaxation amidst a serene atmosphere with meticulous service in every detail.	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
60	en	btn_book_online	Book Online	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
61	en	btn_view_packages	View Packages	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
62	en	about_header	About Us	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
63	en	about_content	We are committed to preserving the wisdom of Thai massage combined with modern spa services to ensure true relaxation for all our customers. Our therapists are certified professionals.	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
64	en	about_point_1	Certified Therapists by Ministry of Public Health	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
65	en	about_point_2	100% Organic Herbal Products	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
66	en	about_point_3	Clean & Safe, SHA Plus+ Standard	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
67	en	service_header	Our Services	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
68	en	service_title	Recommended Packages	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
69	en	svc_1_title	Royal Thai Massage	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
70	en	badge_popular	Popular	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
71	en	svc_1_desc	Relieves muscle tension and pain, balances body elements using acupressure and stretching techniques.	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
72	en	unit_mins	mins	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
73	en	svc_2_title	Aroma Oil Massage	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
74	en	svc_2_desc	Relieve stress with therapeutic scents and gentle massage strokes. Moisturizes skin and promotes sleep.	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
75	en	svc_3_title	Foot Massage	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
76	en	svc_3_desc	Stimulates blood circulation and nervous system through foot reflexology. Reduces fatigue from walking or standing.	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
77	en	btn_all_services	View All Services	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
78	en	contact_header	Contact & Booking	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
79	en	contact_title	Visit Us for Relaxation	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
80	en	lbl_address	Address	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
82	en	lbl_phone	Phone	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
86	en	form_title	Online Booking Form	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
87	en	form_name	Full Name	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
88	en	form_phone	Phone Number	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
89	en	form_service	Select Service	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
90	en	opt_select	Choose a service...	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
91	en	form_date	Date	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
92	en	form_time	Time	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
93	en	form_note	Additional Notes	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
94	en	btn_confirm_booking	Confirm Booking	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
95	en	footer_desc	A health-focused Thai massage shop attentive to every detail for your true relaxation.	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
96	en	footer_links	Quick Links	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
97	en	footer_news	Newsletter	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
98	en	footer_news_desc	Subscribe to receive monthly special discounts.	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
99	en	btn_send	Send	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
100	en	booking_success	Booking successful! We will contact you soon.	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
101	en	booking_error	An error occurred. Please try again.	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
102	en	booking_loading	Submitting...	2025-12-06 03:37:45.514201	2025-12-06 03:37:45.514201	\N	\N
103	zh	nav_subtitle	泰式按摩	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
104	zh	nav_home	首页	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
105	zh	nav_about	关于我们	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
106	zh	nav_services	服务项目	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
107	zh	nav_book	立即预订	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
108	zh	hero_subtitle	放松的艺术	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
109	zh	hero_title	通过正宗泰式按摩<br>恢复身体平衡	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
110	zh	hero_desc	在宁静的氛围中体验卓越的放松，享受无微不至的服务。	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
111	zh	btn_book_online	在线预订	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
112	zh	btn_view_packages	查看套餐	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
113	zh	about_header	关于我们	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
114	zh	about_content	我们致力于传承泰式按摩智慧，结合现代水疗服务，为所有客户提供真正的放松。我们的理疗师均经过专业认证。	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
115	zh	about_point_1	拥有公共卫生部认证的理疗师	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
116	zh	about_point_2	使用 100% 有机草本产品	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
117	zh	about_point_3	清洁安全，SHA Plus+ 标准	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
118	zh	service_header	我们的服务	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
119	zh	service_title	推荐套餐	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
120	zh	svc_1_title	皇家泰式按摩	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
121	zh	badge_popular	热门	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
122	zh	svc_1_desc	通过指压和拉伸技术，缓解肌肉紧张和疼痛，平衡身体元素。	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
123	zh	unit_mins	分钟	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
124	zh	svc_2_title	香薰精油按摩	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
125	zh	svc_2_desc	通过治疗性香味和轻柔的按摩缓解压力。滋润肌肤，促进睡眠。	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
126	zh	svc_3_title	足部按摩	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
127	zh	svc_3_desc	通过足部反射疗法刺激血液循环和神经系统。减少行走或久站引起的疲劳。	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
128	zh	btn_all_services	查看所有服务	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
129	zh	contact_header	联系预订	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
130	zh	contact_title	来这里放松一下	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
131	zh	lbl_address	地址	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
133	zh	lbl_phone	电话	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
137	zh	form_title	在线预订表	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
83	en	txt_phone	+66 861-909-669	2025-12-06 03:37:45.514201	2025-12-06 03:48:46.065337	\N	\N
84	en	txt_line	iam_num	2025-12-06 03:37:45.514201	2025-12-06 03:48:46.07168	\N	\N
134	zh	txt_phone	+66 861-909-669	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
135	zh	txt_line	iam_num	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
136	zh	txt_opening_hours	周一至周五：10:00-22:00 周六至周日：10:00-22:00	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
85	en	txt_opening_hours	Mon-Fri: 10am-22pm Sat-Sun: 10am-22pm	2025-12-06 03:37:45.514201	2025-12-06 03:48:46.077278	\N	\N
132	zh	txt_address	3/10 Sukkasem Rd., Suthep Subdistrict, Mueang Chiang Mai 50200 Thailand	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
138	zh	form_name	全名	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
139	zh	form_phone	电话号码	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
140	zh	form_service	选择服务	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
141	zh	opt_select	请选择服务...	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
142	zh	form_date	日期	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
143	zh	form_time	时间	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
145	zh	btn_confirm_booking	确认预订	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
146	zh	footer_desc	一家注重细节的健康泰式按摩店，为您带来真正的放松。	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
147	zh	footer_links	快速链接	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
148	zh	footer_news	时事通讯	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
149	zh	footer_news_desc	订阅以接收每月特别折扣。	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
150	zh	btn_send	发送	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
151	zh	booking_success	预订成功！我们会尽快与您联系。	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
152	zh	booking_error	发生错误，请重试。	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
153	zh	booking_loading	提交中...	2025-12-06 03:37:45.516615	2025-12-06 03:37:45.516615	\N	\N
154	ko	nav_subtitle	태국 마사지	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
155	ko	nav_home	홈	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
156	ko	nav_about	소개	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
157	ko	nav_services	서비스	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
158	ko	nav_book	예약하기	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
159	ko	hero_subtitle	휴식의 예술	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
160	ko	hero_title	정통 타이 마사지로<br>신체 밸런스 회복	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
161	ko	hero_desc	고요한 분위기 속에서 세심한 서비스와 함께 최고의 휴식을 경험하세요.	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
162	ko	btn_book_online	온라인 예약	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
163	ko	btn_view_packages	패키지 보기	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
164	ko	about_header	회사 소개	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
165	ko	about_content	우리는 타이 마사지의 지혜와 현대적인 스파 서비스를 결합하여 모든 고객에게 진정한 휴식을 제공하기 위해 노력합니다. 전문 자격증을 보유한 테라피스트가 관리합니다.	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
166	ko	about_point_1	보건부 인증 테라피스트	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
167	ko	about_point_2	100% 유기농 허브 제품 사용	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
168	ko	about_point_3	청결하고 안전한 SHA Plus+ 기준	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
169	ko	service_header	서비스	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
170	ko	service_title	추천 패키지	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
171	ko	svc_1_title	로열 타이 마사지	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
172	ko	badge_popular	인기	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
173	ko	svc_1_desc	지압과 스트레칭 기술을 사용하여 근육 긴장과 통증을 완화하고 신체 균형을 맞춥니다.	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
174	ko	unit_mins	분	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
175	ko	svc_2_title	아로마 오일 마사지	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
176	ko	svc_2_desc	치료 향기와 부드러운 마사지로 스트레스를 완화합니다. 피부 보습과 수면에 도움을 줍니다.	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
177	ko	svc_3_title	발 마사지	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
178	ko	svc_3_desc	발 반사 요법을 통해 혈액 순환과 신경계를 자극합니다. 걷거나 오래 서 있어서 생긴 피로를 줄여줍니다.	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
179	ko	btn_all_services	모든 서비스 보기	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
180	ko	contact_header	예약 문의	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
181	ko	contact_title	휴식을 위해 방문하세요	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
182	ko	lbl_address	주소	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
184	ko	lbl_phone	전화번호	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
188	ko	form_title	온라인 예약 양식	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
189	ko	form_name	이름	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
190	ko	form_phone	전화번호	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
191	ko	form_service	서비스 선택	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
192	ko	opt_select	서비스를 선택하세요...	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
193	ko	form_date	날짜	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
194	ko	form_time	시간	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
195	ko	form_note	추가 사항	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
196	ko	btn_confirm_booking	예약 확정	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
197	ko	footer_desc	진정한 휴식을 위해 모든 디테일에 주의를 기울이는 헬스 포커스 타이 마사지 샵입니다.	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
198	ko	footer_links	빠른 링크	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
199	ko	footer_news	뉴스레터	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
200	ko	footer_news_desc	월간 특별 할인을 받으려면 구독하세요.	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
201	ko	btn_send	보내기	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
202	ko	booking_success	예약이 완료되었습니다! 곧 연락드리겠습니다.	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
203	ko	booking_error	오류가 발생했습니다. 다시 시도해주세요.	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
204	ko	booking_loading	제출 중...	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
205	ja	nav_subtitle	タイ古式マッサージ	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
206	ja	nav_home	ホーム	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
207	ja	nav_about	当店について	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
208	ja	nav_services	メニュー	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
209	ja	nav_book	今すぐ予約	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
210	ja	hero_subtitle	究極のリラクゼーション	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
211	ja	hero_title	伝統的なタイ古式マッサージで<br>身体のバランスを整える	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
212	ja	hero_desc	静寂な雰囲気の中で、細部まで行き届いたサービスと共に、極上のリラクゼーションをご体験ください。	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
213	ja	btn_book_online	オンライン予約	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
214	ja	btn_view_packages	料金を見る	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
215	ja	about_header	当店について	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
216	ja	about_content	タイマッサージの知恵と現代のスパサービスを融合させ、すべてのお客様に真の休息を提供することをお約束します。セラピストは全員認定資格を持っています。	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
187	ko	txt_opening_hours	월-금: 10:00-22:00 토-일: 10:00-22:00	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
186	ko	txt_line	iam_num	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
185	ko	txt_phone	+66 861-909-669	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
217	ja	about_point_1	公衆衛生省認定セラピスト	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
218	ja	about_point_2	100%オーガニックハーブ製品使用	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
219	ja	about_point_3	清潔・安全 SHA Plus+ 基準	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
220	ja	service_header	サービス	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
221	ja	service_title	おすすめコース	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
222	ja	svc_1_title	ロイヤルタイ古式マッサージ	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
223	ja	badge_popular	人気	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
224	ja	svc_1_desc	指圧とストレッチの技法を用いて、筋肉の緊張や痛みを和らげ、身体のバランスを整えます。	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
225	ja	unit_mins	分	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
226	ja	svc_2_title	アロマオイルマッサージ	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
227	ja	svc_2_desc	癒しの香りと優しいマッサージでストレスを解消します。肌に潤いを与え、良質な睡眠を促します。	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
228	ja	svc_3_title	フットマッサージ	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
229	ja	svc_3_desc	足裏反射区療法を通じて血液循環と神経系を刺激します。歩行や長時間の立ち仕事による疲労を軽減します。	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
230	ja	btn_all_services	すべてのメニューを見る	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
231	ja	contact_header	ご予約・お問い合わせ	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
232	ja	contact_title	癒しの空間へようこそ	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
233	ja	lbl_address	住所	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
235	ja	lbl_phone	電話番号	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
239	ja	form_title	オンライン予約フォーム	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
240	ja	form_name	お名前	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
241	ja	form_phone	電話番号	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
242	ja	form_service	コース選択	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
243	ja	opt_select	コースを選択...	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
244	ja	form_date	日付	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
245	ja	form_time	時間	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
246	ja	form_note	備考	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
247	ja	btn_confirm_booking	予約を確定する	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
248	ja	footer_desc	お客様の真の休息のために、細部までこだわった健康志向のタイマッサージ店です。	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
249	ja	footer_links	クイックリンク	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
250	ja	footer_news	ニュースレター	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
251	ja	footer_news_desc	登録して月間特別割引を受け取る。	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
252	ja	btn_send	送信	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
253	ja	booking_success	予約が完了しました！すぐにご連絡いたします。	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
254	ja	booking_error	エラーが発生しました。もう一度お試しください。	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
255	ja	booking_loading	送信中...	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
81	en	txt_address	3/10 Sukkasem Rd., Suthep Subdistrict, Mueang Chiang Mai 50200 Thailand	2025-12-06 03:37:45.514201	2025-12-06 03:48:46.058554	\N	\N
257	th	qr_code_line	/uploads/media/media-1765003120305-310418875.png	2025-12-06 06:47:26.182239	2025-12-06 06:47:26.182239	\N	\N
258	th	qr_code_wechat	/uploads/media/media-1765003142252-695263586.png	2025-12-06 06:47:30.069946	2025-12-06 06:47:30.069946	\N	\N
256	th	txt_map_link	https://maps.app.goo.gl/cjFF5kRswzd6LZRX7	2025-12-06 04:11:25.339185	2025-12-06 07:06:27.985819	\N	\N
32	th	txt_phone	+66 861-909-669	2025-12-06 03:37:45.509531	2025-12-06 18:15:47.074741	\N	\N
34	th	txt_opening_hours	จันทร์-ศุกร์: 10:00-22:00 น. เสาร์-อาทิตย์: 10:00-22:00 น.	2025-12-06 03:37:45.509531	2025-12-06 18:15:47.083927	\N	\N
183	ko	txt_address	3/10 Sukkasem Rd., Suthep Subdistrict, Mueang Chiang Mai 50200 Thailand	2025-12-06 03:37:45.519233	2025-12-06 03:37:45.519233	\N	\N
234	ja	txt_address	3/10 Sukkasem Rd., Suthep Subdistrict, Mueang Chiang Mai 50200 Thailand	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
236	ja	txt_phone	+66 861-909-669	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
237	ja	txt_line	iam_num	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
238	ja	txt_opening_hours	月-金: 10:00-22:00 土-日: 10:00-22:00	2025-12-06 03:37:45.521938	2025-12-06 03:37:45.521938	\N	\N
259	th	btn_show_less	แสดงน้อยลง	2025-12-07 14:04:33.084407	2025-12-07 14:04:33.084407	\N	\N
260	en	btn_show_less	Show Less	2025-12-07 14:04:33.084407	2025-12-07 14:04:33.084407	\N	\N
261	zh	btn_show_less	显示较少	2025-12-07 14:04:33.084407	2025-12-07 14:04:33.084407	\N	\N
262	ko	btn_show_less	간단히 보기	2025-12-07 14:04:33.084407	2025-12-07 14:04:33.084407	\N	\N
264	th	service_details	รายละเอียดบริการ	2025-12-08 00:00:00.000000	2025-12-08 00:00:00.000000	\N	\N
265	en	service_details	Service Details	2025-12-08 00:00:00.000000	2025-12-08 00:00:00.000000	\N	\N
266	zh	service_details	服务详情	2025-12-08 00:00:00.000000	2025-12-08 00:00:00.000000	\N	\N
267	ko	service_details	서비스 상세 정보	2025-12-08 00:00:00.000000	2025-12-08 00:00:00.000000	\N	\N
268	ja	service_details	サービス詳細	2025-12-08 00:00:00.000000	2025-12-08 00:00:00.000000	\N	\N
269	th	btn_book_this	จองแพ็กเกจนี้	2025-12-08 00:00:00.000000	2025-12-08 00:00:00.000000	\N	\N
270	en	btn_book_this	Book this package	2025-12-08 00:00:00.000000	2025-12-08 00:00:00.000000	\N	\N
271	zh	btn_book_this	预订此套餐	2025-12-08 00:00:00.000000	2025-12-08 00:00:00.000000	\N	\N
272	ko	btn_book_this	이 패키지 예약하기	2025-12-08 00:00:00.000000	2025-12-08 00:00:00.000000	\N	\N
273	ja	btn_book_this	このパッケージを予約する	2025-12-08 00:00:00.000000	2025-12-08 00:00:00.000000	\N	\N
\.


--
-- Name: about_content_id_seq; Type: SEQUENCE SET; Schema: public; Owner: thaimassage_user
--

SELECT pg_catalog.setval('public.about_content_id_seq', 160, true);


--
-- Name: admin_users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: thaimassage_user
--

SELECT pg_catalog.setval('public.admin_users_id_seq', 1, true);


--
-- Name: bookings_id_seq; Type: SEQUENCE SET; Schema: public; Owner: thaimassage_user
--

SELECT pg_catalog.setval('public.bookings_id_seq', 1, true);


--
-- Name: media_files_id_seq; Type: SEQUENCE SET; Schema: public; Owner: thaimassage_user
--

SELECT pg_catalog.setval('public.media_files_id_seq', 17, true);


--
-- Name: services_id_seq; Type: SEQUENCE SET; Schema: public; Owner: thaimassage_user
--

SELECT pg_catalog.setval('public.services_id_seq', 9, true);


--
-- Name: translations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: thaimassage_user
--

SELECT pg_catalog.setval('public.translations_id_seq', 263, true);


--
-- Name: about_content about_content_language_code_key; Type: CONSTRAINT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.about_content
    ADD CONSTRAINT about_content_language_code_key UNIQUE (language_code);


--
-- Name: about_content about_content_pkey; Type: CONSTRAINT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.about_content
    ADD CONSTRAINT about_content_pkey PRIMARY KEY (id);


--
-- Name: admin_users admin_users_pkey; Type: CONSTRAINT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.admin_users
    ADD CONSTRAINT admin_users_pkey PRIMARY KEY (id);


--
-- Name: admin_users admin_users_username_key; Type: CONSTRAINT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.admin_users
    ADD CONSTRAINT admin_users_username_key UNIQUE (username);


--
-- Name: bookings bookings_pkey; Type: CONSTRAINT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.bookings
    ADD CONSTRAINT bookings_pkey PRIMARY KEY (id);


--
-- Name: media_files media_files_pkey; Type: CONSTRAINT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.media_files
    ADD CONSTRAINT media_files_pkey PRIMARY KEY (id);


--
-- Name: media_files media_files_slot_name_key; Type: CONSTRAINT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.media_files
    ADD CONSTRAINT media_files_slot_name_key UNIQUE (slot_name);


--
-- Name: services services_pkey; Type: CONSTRAINT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.services
    ADD CONSTRAINT services_pkey PRIMARY KEY (id);


--
-- Name: site_settings site_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.site_settings
    ADD CONSTRAINT site_settings_pkey PRIMARY KEY (setting_key);


--
-- Name: translations translations_language_code_translation_key_key; Type: CONSTRAINT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.translations
    ADD CONSTRAINT translations_language_code_translation_key_key UNIQUE (language_code, translation_key);


--
-- Name: translations translations_pkey; Type: CONSTRAINT; Schema: public; Owner: thaimassage_user
--

ALTER TABLE ONLY public.translations
    ADD CONSTRAINT translations_pkey PRIMARY KEY (id);


--
-- Name: idx_about_language; Type: INDEX; Schema: public; Owner: thaimassage_user
--

CREATE INDEX idx_about_language ON public.about_content USING btree (language_code);


--
-- Name: idx_booking_date; Type: INDEX; Schema: public; Owner: thaimassage_user
--

CREATE INDEX idx_booking_date ON public.bookings USING btree (booking_date);


--
-- Name: idx_booking_phone; Type: INDEX; Schema: public; Owner: thaimassage_user
--

CREATE INDEX idx_booking_phone ON public.bookings USING btree (phone_number);


--
-- Name: idx_booking_status; Type: INDEX; Schema: public; Owner: thaimassage_user
--

CREATE INDEX idx_booking_status ON public.bookings USING btree (status);


--
-- Name: idx_language_code; Type: INDEX; Schema: public; Owner: thaimassage_user
--

CREATE INDEX idx_language_code ON public.translations USING btree (language_code);


--
-- Name: idx_media_category; Type: INDEX; Schema: public; Owner: thaimassage_user
--

CREATE INDEX idx_media_category ON public.media_files USING btree (category);


--
-- Name: idx_media_created; Type: INDEX; Schema: public; Owner: thaimassage_user
--

CREATE INDEX idx_media_created ON public.media_files USING btree (created_at DESC);


--
-- Name: idx_media_type; Type: INDEX; Schema: public; Owner: thaimassage_user
--

CREATE INDEX idx_media_type ON public.media_files USING btree (file_type);


--
-- Name: idx_services_active; Type: INDEX; Schema: public; Owner: thaimassage_user
--

CREATE INDEX idx_services_active ON public.services USING btree (is_active);


--
-- Name: idx_services_order; Type: INDEX; Schema: public; Owner: thaimassage_user
--

CREATE INDEX idx_services_order ON public.services USING btree (sort_order);


--
-- Name: idx_translation_key; Type: INDEX; Schema: public; Owner: thaimassage_user
--

CREATE INDEX idx_translation_key ON public.translations USING btree (translation_key);


--
-- PostgreSQL database dump complete
--

\unrestrict aRUpNi5ZUvAv0lwkLg3zHOmqTXbV5c4hP3yRBAX0fAUcHGW8n24ZtdG4vFM4wqT

