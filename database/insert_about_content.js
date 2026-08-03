const { Pool } = require('pg');
require('dotenv').config();

const pool = new Pool({
  host: process.env.DB_HOST || 'db',
  port: process.env.DB_PORT || 5432,
  database: process.env.DB_NAME || 'thaimassage',
  user: process.env.DB_USER || 'thaimassage_user',
  password: process.env.DB_PASSWORD || 'thaimassage_pass',
  client_encoding: 'UTF8',
});

const aboutContent = {
  th: `<h2>เกี่ยวกับเรา</h2>
<h1>Porjai Massage</h1>
<p>เรามุ่งมั่นที่จะสืบสานภูมิปัญญาการนวดแผนไทย ผสมผสานกับการบริการแบบสปาสมัยใหม่ เพื่อให้ลูกค้าทุกท่านได้รับการพักผ่อนอย่างแท้จริง ทีมงาน therapist ของเราทุกคนผ่านการอบรมและมีใบรับรองมาตรฐานวิชาชีพ</p>
<ul>
  <li>Therapist มีใบรับรองกระทรวงสารารณสุข</li>
  <li>ใช้ผลิตภัณฑ์สมุนไพรออร์แกนิก 100%</li>
  <li>สะอาด ปลอดภัย มาตรฐาน SHA Plus+</li>
</ul>`,
  en: `<h2>About Us</h2>
<h1>Porjai Massage</h1>
<p>We are committed to preserving the wisdom of traditional Thai massage, combined with modern spa services, to provide genuine relaxation for all our customers. All our therapists are trained and certified to professional standards.</p>
<ul>
  <li>Therapists are certified by the Ministry of Public Health</li>
  <li>Uses 100% organic herbal products</li>
  <li>Clean, safe, SHA Plus+ standard</li>
</ul>`,
  zh: `<h2>关于我们</h2>
<h1>Porjai Massage</h1>
<p>我们致力于传承传统泰式按摩的智慧，结合现代水疗服务，为所有客户提供真正的放松体验。我们所有的治疗师都经过培训并获得专业认证。</p>
<ul>
  <li>治疗师获得公共卫生部认证</li>
  <li>使用100%有机草药产品</li>
  <li>清洁、安全、SHA Plus+标准</li>
</ul>`,
  ko: `<h2>회사 소개</h2>
<h1>Porjai Massage</h1>
<p>우리는 전통 태국 마사지의 지혜를 보존하고 현대적인 스파 서비스와 결합하여 모든 고객에게 진정한 휴식을 제공하는 데 전념하고 있습니다. 우리의 모든 치료사는 전문 표준에 따라 교육을 받고 인증을 받았습니다.</p>
<ul>
  <li>치료사는 보건복지부 인증을 받았습니다</li>
  <li>100% 유기농 허브 제품 사용</li>
  <li>깨끗하고 안전하며 SHA Plus+ 표준</li>
</ul>`,
  ja: `<h2>私たちについて</h2>
<h1>Porjai Massage</h1>
<p>私たちは伝統的なタイマッサージの知恵を保存し、現代的なスパサービスと組み合わせて、すべてのお客様に真のリラクゼーションを提供することに取り組んでいます。私たちのすべてのセラピストは、専門的な基準に従って訓練され、認定されています。</p>
<ul>
  <li>セラピストは厚生労働省の認定を受けています</li>
  <li>100%オーガニックハーブ製品を使用</li>
  <li>清潔で安全、SHA Plus+基準</li>
</ul>`
};

async function insertAboutContent() {
  try {
    // Set client encoding
    await pool.query('SET client_encoding = \'UTF8\'');
    
    // Delete existing data
    await pool.query('DELETE FROM about_content');
    
    // Insert new data
    for (const [lang, content] of Object.entries(aboutContent)) {
      await pool.query(
        `INSERT INTO about_content (language_code, content, updated_at) 
         VALUES ($1, $2, NOW()) 
         ON CONFLICT (language_code) 
         DO UPDATE SET content = $2, updated_at = NOW()`,
        [lang, content]
      );
      console.log(`✅ Inserted content for language: ${lang}`);
    }
    
    console.log('✅ All about content inserted successfully!');
    process.exit(0);
  } catch (error) {
    console.error('❌ Error inserting about content:', error);
    process.exit(1);
  }
}

insertAboutContent();

