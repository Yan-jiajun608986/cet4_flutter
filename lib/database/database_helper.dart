import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'cet4.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        username TEXT PRIMARY KEY,
        password TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE words (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        english TEXT NOT NULL,
        chinese TEXT NOT NULL,
        phonetic TEXT DEFAULT "",
        quote TEXT DEFAULT "",
        quoteSource TEXT DEFAULT "",
        quoteChinese TEXT DEFAULT "",
        status TEXT DEFAULT "unlearned",
        lastStudied INTEGER,
        masteredAt INTEGER,
        FOREIGN KEY (username) REFERENCES users(username)
      )
    ''');
    await db.execute('''
      CREATE TABLE stats (
        username TEXT PRIMARY KEY,
        dailyRecords TEXT DEFAULT "{}",
        streak INTEGER DEFAULT 0,
        dailyGoal INTEGER DEFAULT 20,
        FOREIGN KEY (username) REFERENCES users(username)
      )
    ''');
    await _seedData(db);
  }

  Future<void> _seedData(Database db) async {
    final basic = [
      ['abandon','放弃；抛弃','/əˈbændən/'],
      ['ability','能力；才能','/əˈbɪləti/'],
      ['abroad','在国外','/əˈbrɔːd/'],
      ['absence','缺席','/ˈæbsəns/'],
      ['absolute','绝对的','/ˈæbsəluːt/'],
      ['absorb','吸收','/əbˈzɔːrb/'],
      ['abstract','抽象的','/ˈæbstrækt/'],
      ['abundant','丰富的','/əˈbʌndənt/'],
      ['abuse','滥用','/əˈbjuːs/'],
      ['academic','学术的','/ˌækəˈdemɪk/'],
      ['accelerate','加速','/əkˈseləreɪt/'],
      ['accept','接受','/əkˈsept/'],
      ['access','进入；通道','/ˈækses/'],
      ['accompany','陪伴','/əˈkʌmpəni/'],
      ['accomplish','完成','/əˈkɒmplɪʃ/'],
      ['account','账户','/əˈkaʊnt/'],
      ['accurate','准确的','/ˈækjərət/'],
      ['achieve','达到','/əˈtʃiːv/'],
      ['acknowledge','承认','/əkˈnɒlɪdʒ/'],
      ['acquire','获得','/əˈkwaɪər/'],
      ['adapt','适应','/əˈdæpt/'],
      ['adjust','调整','/əˈdʒʌst/'],
      ['admire','钦佩','/ədˈmaɪər/'],
      ['admit','承认','/ədˈmɪt/'],
      ['adopt','采纳','/əˈdɒpt/'],
      ['advance','前进','/ədˈvɑːns/'],
      ['advantage','优势','/ədˈvɑːntɪdʒ/'],
      ['advise','建议','/ədˈvaɪz/'],
      ['affair','事务','/əˈfer/'],
      ['affect','影响','/əˈfekt/'],
      ['afford','担负得起','/əˈfɔːrd/'],
      ['aggressive','好斗的','/əˈɡresɪv/'],
      ['agreement','协议','/əˈɡriːmənt/'],
      ['amaze','使惊奇','/əˈmeɪz/'],
      ['ambition','雄心','/æmˈbɪʃn/'],
      ['analyze','分析','/ˈænəlaɪz/'],
      ['ancient','古代的','/ˈeɪnʃənt/'],
      ['anniversary','周年纪念','/ˌænɪˈvɜːrsəri/'],
      ['announce','宣布','/əˈnaʊns/'],
      ['anxiety','焦虑','/æŋˈzaɪəti/'],
      ['apologize','道歉','/əˈpɒlədʒaɪz/'],
      ['appreciate','欣赏','/əˈpriːʃieɪt/'],
      ['approach','接近','/əˈproʊtʃ/'],
      ['approve','批准','/əˈpruːv/'],
      ['argue','争论','/ˈɑːrɡjuː/'],
      ['arrange','安排','/əˈreɪndʒ/'],
      ['artificial','人造的','/ˌɑːrtɪˈfɪʃl/'],
      ['assess','评估','/əˈses/'],
      ['assign','分配','/əˈsaɪn/'],
      ['assist','帮助','/əˈsɪst/'],
      ['assume','假设','/əˈsjuːm/'],
      ['atmosphere','气氛','/ˈætməsfɪr/'],
      ['attempt','尝试','/əˈtempt/'],
      ['attend','参加','/əˈtend/'],
      ['attitude','态度','/ˈætɪtjuːd/'],
      ['attract','吸引','/əˈtrækt/'],
      ['audience','观众','/ˈɔːdiəns/'],
      ['authority','权威','/ɔːˈθɒrəti/'],
      ['available','可用的','/əˈveɪləbl/'],
      ['average','平均的','/ˈævərɪdʒ/'],
      ['avoid','避免','/əˈvɔɪd/'],
      ['aware','意识到的','/əˈwer/'],
      ['balance','平衡','/ˈbæləns/'],
      ['bargain','便宜货','/ˈbɑːrɡən/'],
      ['barrier','障碍','/ˈbæriər/'],
      ['behave','行为','/bɪˈheɪv/'],
      ['belong','属于','/bɪˈlɒŋ/'],
      ['benefit','好处','/ˈbenɪfɪt/'],
      ['blame','责备','/bleɪm/'],
      ['bold','大胆的','/boʊld/'],
      ['bother','打扰','/ˈbɒðər/'],
      ['brand','品牌','/brænd/'],
      ['brilliant','杰出的','/ˈbrɪliənt/'],
      ['budget','预算','/ˈbʌdʒɪt/'],
      ['burden','负担','/ˈbɜːrdn/'],
      ['campaign','运动','/kæmˈpeɪn/'],
      ['capable','有能力的','/ˈkeɪpəbl/'],
      ['career','职业','/kəˈrɪr/'],
      ['challenge','挑战','/ˈtʃælɪndʒ/'],
      ['character','性格','/ˈkærəktər/'],
      ['circumstance','环境','/ˈsɜːrkəmstæns/'],
      ['claim','声称','/kleɪm/'],
      ['climate','气候','/ˈklaɪmət/'],
      ['colleague','同事','/ˈkɒliːɡ/'],
      ['command','命令','/kəˈmænd/'],
      ['comment','评论','/ˈkɒment/'],
      ['commit','承诺','/kəˈmɪt/'],
      ['communicate','交流','/kəˈmjuːnɪkeɪt/'],
      ['community','社区','/kəˈmjuːnəti/'],
      ['compare','比较','/kəmˈper/'],
      ['compete','竞争','/kəmˈpiːt/'],
      ['complain','抱怨','/kəmˈpleɪn/'],
      ['complex','复杂的','/ˈkɒmpleks/'],
      ['concentrate','集中','/ˈkɒnsntreɪt/'],
      ['concept','概念','/ˈkɒnsept/'],
      ['concern','关心','/kənˈsɜːrn/'],
      ['conclude','得出结论','/kənˈkluːd/'],
      ['confident','自信的','/ˈkɒnfɪdənt/'],
      ['confirm','确认','/kənˈfɜːrm/'],
      ['conflict','冲突','/kənˈflɪkt/'],
      ['connect','连接','/kəˈnekt/'],
      ['consequence','后果','/ˈkɒnsɪkwəns/'],
      ['consider','考虑','/kənˈsɪdər/'],
      ['constant','持续的','/ˈkɒnstənt/'],
      ['construct','建造','/kənˈstrʌkt/'],
      ['consume','消费','/kənˈsjuːm/'],
      ['contact','联系','/ˈkɒntækt/'],
      ['contain','包含','/kənˈteɪn/'],
      ['content','内容','/ˈkɒntent/'],
      ['context','上下文','/ˈkɒntekst/'],
      ['contract','合同','/ˈkɒntrækt/'],
      ['contribute','贡献','/kənˈtrɪbjuːt/'],
      ['convenient','方便的','/kənˈviːniənt/'],
      ['convince','说服','/kənˈvɪns/'],
      ['cooperate','合作','/koʊˈɒpəreɪt/'],
      ['creative','创造性的','/kriˈeɪtɪv/'],
      ['crime','犯罪','/kraɪm/'],
      ['crisis','危机','/ˈkraɪsɪs/'],
      ['criticize','批评','/ˈkrɪtɪsaɪz/'],
      ['crucial','关键的','/ˈkruːʃl/'],
      ['culture','文化','/ˈkʌltʃər/'],
      ['current','当前的','/ˈkʌrənt/'],
      ['debate','辩论','/dɪˈbeɪt/'],
      ['decade','十年','/ˈdekeɪd/'],
      ['decline','下降','/dɪˈklaɪn/'],
      ['defend','防御','/dɪˈfend/'],
      ['define','定义','/dɪˈfaɪn/'],
      ['definitely','肯定地','/ˈdefɪnətli/'],
      ['deliver','递送','/dɪˈlɪvər/'],
      ['demand','要求','/dɪˈmænd/'],
      ['demonstrate','演示','/ˈdemənstreɪt/'],
      ['deny','否认','/dɪˈnaɪ/'],
      ['depend','依赖','/dɪˈpend/'],
      ['describe','描述','/dɪˈskraɪb/'],
      ['deserve','值得','/dɪˈzɜːrv/'],
      ['desire','渴望','/dɪˈzaɪər/'],
      ['desperate','绝望的','/ˈdespərət/'],
      ['despite','尽管','/dɪˈspaɪt/'],
      ['destroy','破坏','/dɪˈstrɔɪ/'],
      ['determine','决定','/dɪˈtɜːrmɪn/'],
      ['develop','发展','/dɪˈveləp/'],
      ['device','设备','/dɪˈvaɪs/'],
      ['devote','致力于','/dɪˈvoʊt/'],
      ['digital','数字的','/ˈdɪdʒɪtl/'],
      ['disappear','消失','/ˌdɪsəˈpɪr/'],
      ['discover','发现','/dɪˈskʌvər/'],
      ['disease','疾病','/dɪˈziːz/'],
      ['display','展示','/dɪˈspleɪ/'],
      ['distinguish','区分','/dɪˈstɪŋɡwɪʃ/'],
      ['diverse','多样的','/daɪˈvɜːrs/'],
      ['domestic','国内的','/dəˈmestɪk/'],
      ['dominate','支配','/ˈdɒmɪneɪt/'],
      ['economy','经济','/ɪˈkɒnəmi/'],
      ['efficient','高效的','/ɪˈfɪʃnt/'],
      ['eliminate','消除','/ɪˈlɪmɪneɪt/'],
      ['emerge','出现','/iˈmɜːrdʒ/'],
      ['emotion','情感','/ɪˈmoʊʃn/'],
      ['employ','雇用','/ɪmˈplɔɪ/'],
      ['enable','使能够','/ɪˈneɪbl/'],
      ['encounter','遇到','/ɪnˈkaʊntər/'],
      ['encourage','鼓励','/ɪnˈkʌrɪdʒ/'],
      ['engage','参与','/ɪnˈɡeɪdʒ/'],
      ['enormous','巨大的','/ɪˈnɔːrməs/'],
      ['ensure','确保','/ɪnˈʃʊr/'],
      ['enterprise','企业','/ˈentərpraɪz/'],
      ['enthusiasm','热情','/ɪnˈθjuːziæzəm/'],
      ['environment','环境','/ɪnˈvaɪrənmənt/'],
      ['essential','必要的','/ɪˈsenʃl/'],
      ['establish','建立','/ɪˈstæblɪʃ/'],
      ['estimate','估计','/ˈestɪmeɪt/'],
      ['evaluate','评估','/ɪˈvæljueɪt/'],
      ['evidence','证据','/ˈevɪdəns/'],
      ['examine','检查','/ɪɡˈzæmɪn/'],
      ['exchange','交换','/ɪksˈtʃeɪndʒ/'],
      ['expand','扩展','/ɪkˈspænd/'],
      ['expect','期望','/ɪkˈspekt/'],
      ['experiment','实验','/ɪkˈsperɪmənt/'],
      ['expert','专家','/ˈekspɜːrt/'],
      ['explain','解释','/ɪkˈspleɪn/'],
      ['explore','探索','/ɪkˈsplɔːr/'],
      ['export','出口','/ɪkˈspɔːrt/'],
      ['expose','暴露','/ɪkˈspoʊz/'],
      ['extend','扩展','/ɪkˈstend/'],
      ['extreme','极端的','/ɪkˈstriːm/'],
      ['faith','信仰','/feɪθ/'],
      ['familiar','熟悉的','/fəˈmɪliər/'],
      ['fashion','时尚','/ˈfæʃn/'],
      ['feature','特征','/ˈfiːtʃər/'],
      ['finance','金融','/ˈfaɪnæns/'],
      ['flexible','灵活的','/ˈfleksəbl/'],
      ['focus','焦点','/ˈfoʊkəs/'],
      ['forbid','禁止','/fərˈbɪd/'],
      ['foreign','外国的','/ˈfɒrɪn/'],
      ['formal','正式的','/ˈfɔːrml/'],
      ['former','以前的','/ˈfɔːrmər/'],
      ['fortune','财富','/ˈfɔːrtʃuːn/'],
      ['foundation','基础','/faʊnˈdeɪʃn/'],
      ['frequent','频繁的','/ˈfriːkwənt/'],
      ['fulfill','实现','/fʊlˈfɪl/'],
      ['function','功能','/ˈfʌŋkʃn/'],
      ['fundamental','基本的','/ˌfʌndəˈmentl/'],
      ['generate','产生','/ˈdʒenəreɪt/'],
      ['generous','慷慨的','/ˈdʒenərəs/'],
      ['global','全球的','/ˈɡloʊbl/'],
      ['harmony','和谐','/ˈhɑːrməni/'],
      ['hesitate','犹豫','/ˈhezɪteɪt/'],
      ['highlight','强调','/ˈhaɪlaɪt/'],
      ['identity','身份','/aɪˈdentəti/'],
      ['ignore','忽视','/ɪɡˈnɔːr/'],
      ['illustrate','说明','/ˈɪləstreɪt/'],
      ['immediate','立即的','/ɪˈmiːdiət/'],
      ['impact','影响','/ˈɪmpækt/'],
      ['implement','实施','/ˈɪmplɪment/'],
      ['imply','暗示','/ɪmˈplaɪ/'],
      ['impress','留下印象','/ɪmˈpres/'],
      ['income','收入','/ˈɪnkʌm/'],
      ['independent','独立的','/ˌɪndɪˈpendənt/'],
      ['indicate','表明','/ˈɪndɪkeɪt/'],
      ['individual','个人的','/ˌɪndɪˈvɪdʒuəl/'],
      ['industry','工业','/ˈɪndəstri/'],
      ['influence','影响','/ˈɪnfluəns/'],
      ['inform','通知','/ɪnˈfɔːrm/'],
      ['initial','最初的','/ɪˈnɪʃl/'],
      ['innocent','无辜的','/ˈɪnəsnt/'],
      ['inspire','激励','/ɪnˈspaɪər/'],
      ['intelligence','智力','/ɪnˈtelɪdʒəns/'],
      ['intend','打算','/ɪnˈtend/'],
      ['intense','强烈的','/ɪnˈtens/'],
      ['interpret','解释','/ɪnˈtɜːrprɪt/'],
      ['invest','投资','/ɪnˈvest/'],
      ['investigate','调查','/ɪnˈvestɪɡeɪt/'],
      ['involve','涉及','/ɪnˈvɒlv/'],
      ['isolate','孤立','/ˈaɪsəleɪt/'],
      ['issue','问题','/ˈɪʃuː/'],
      ['justice','正义','/ˈdʒʌstɪs/'],
      ['justify','证明正当','/ˈdʒʌstɪfaɪ/'],
      ['launch','发射','/lɔːntʃ/'],
      ['maintain','维持','/meɪnˈteɪn/'],
      ['measure','测量','/ˈmeʒər/'],
      ['mental','精神的','/ˈmentl/'],
      ['military','军事的','/ˈmɪləteri/'],
      ['minority','少数','/maɪˈnɒrəti/'],
      ['mission','使命','/ˈmɪʃn/'],
      ['modest','谦虚的','/ˈmɒdɪst/'],
      ['monitor','监视','/ˈmɒnɪtər/'],
      ['moral','道德的','/ˈmɒrəl/'],
      ['motivate','激励','/ˈmoʊtɪveɪt/'],
      ['negotiate','谈判','/nɪˈɡoʊʃieɪt/'],
      ['network','网络','/ˈnetwɜːrk/'],
      ['normal','正常的','/ˈnɔːrml/'],
      ['numerous','许多的','/ˈnjuːmərəs/'],
      ['obvious','明显的','/ˈɒbviəs/'],
      ['occupy','占据','/ˈɒkjupaɪ/'],
      ['official','官方的','/əˈfɪʃl/'],
      ['operate','操作','/ˈɒpəreɪt/'],
      ['opponent','对手','/əˈpoʊnənt/'],
      ['organize','组织','/ˈɔːrɡənaɪz/'],
      ['original','原来的','/əˈrɪdʒənl/'],
      ['outcome','结果','/ˈaʊtkʌm/'],
      ['participate','参加','/pɑːrˈtɪsɪpeɪt/'],
      ['particular','特别的','/pərˈtɪkjələr/'],
      ['patience','耐心','/ˈpeɪʃns/'],
      ['perform','表演','/pərˈfɔːrm/'],
      ['permanent','永久的','/ˈpɜːrmənənt/'],
      ['permit','允许','/pərˈmɪt/'],
      ['phenomenon','现象','/fɪˈnɒmɪnən/'],
      ['philosophy','哲学','/fɪˈlɒsəfi/'],
      ['physical','身体的','/ˈfɪzɪkl/'],
      ['policy','政策','/ˈpɒləsi/'],
      ['political','政治的','/pəˈlɪtɪkl/'],
      ['popular','流行的','/ˈpɒpjələr/'],
      ['portion','部分','/ˈpɔːrʃn/'],
      ['positive','积极的','/ˈpɒzətɪv/'],
      ['possess','拥有','/pəˈzes/'],
      ['potential','潜力','/pəˈtenʃl/'],
      ['poverty','贫穷','/ˈpɒvərti/'],
      ['practical','实际的','/ˈpræktɪkl/'],
      ['precious','珍贵的','/ˈpreʃəs/'],
      ['predict','预测','/prɪˈdɪkt/'],
      ['prefer','更喜欢','/prɪˈfɜːr/'],
      ['preserve','保护','/prɪˈzɜːrv/'],
      ['pressure','压力','/ˈpreʃər/'],
      ['previous','以前的','/ˈpriːviəs/'],
      ['principle','原则','/ˈprɪnsəpl/'],
      ['priority','优先','/praɪˈɒrəti/'],
      ['procedure','程序','/prəˈsiːdʒər/'],
      ['process','过程','/ˈprəʊses/'],
      ['profession','职业','/prəˈfeʃn/'],
      ['profit','利润','/ˈprɒfɪt/'],
      ['progress','进步','/ˈprəʊɡres/'],
      ['prohibit','禁止','/prəˈhɪbɪt/'],
      ['project','项目','/ˈprɒdʒekt/'],
      ['promote','促进','/prəˈmoʊt/'],
      ['property','财产','/ˈprɒpərti/'],
      ['propose','提议','/prəˈpoʊz/'],
      ['prospect','前景','/ˈprɒspekt/'],
      ['provide','提供','/prəˈvaɪd/'],
      ['publish','出版','/ˈpʌblɪʃ/'],
      ['pursue','追求','/pərˈsjuː/'],
      ['qualify','合格','/ˈkwɒlɪfaɪ/'],
      ['range','范围','/reɪndʒ/'],
      ['rapid','迅速的','/ˈræpɪd/'],
      ['reality','现实','/riˈæləti/'],
      ['reasonable','合理的','/ˈriːznəbl/'],
      ['recognize','认出','/ˈrekəɡnaɪz/'],
      ['recommend','推荐','/ˌrekəˈmend/'],
      ['recover','恢复','/rɪˈkʌvər/'],
      ['reduce','减少','/rɪˈdjuːs/'],
      ['reflect','反映','/rɪˈflekt/'],
      ['reform','改革','/rɪˈfɔːrm/'],
      ['regard','视为','/rɪˈɡɑːrd/'],
      ['region','地区','/ˈriːdʒən/'],
      ['register','登记','/ˈredʒɪstər/'],
      ['regulate','调节','/ˈreɡjuleɪt/'],
      ['reject','拒绝','/rɪˈdʒekt/'],
      ['relate','联系','/rɪˈleɪt/'],
      ['release','释放','/rɪˈliːs/'],
      ['relevant','相关的','/ˈreləvənt/'],
      ['relief','减轻','/rɪˈliːf/'],
      ['rely','依赖','/rɪˈlaɪ/'],
      ['remain','保持','/rɪˈmeɪn/'],
      ['remark','评论','/rɪˈmɑːrk/'],
      ['remove','移除','/rɪˈmuːv/'],
      ['replace','替代','/rɪˈpleɪs/'],
      ['represent','代表','/ˌreprɪˈzent/'],
      ['reputation','名声','/ˌrepjuˈteɪʃn/'],
      ['request','请求','/rɪˈkwest/'],
      ['require','需要','/rɪˈkwaɪər/'],
      ['research','研究','/rɪˈsɜːrtʃ/'],
      ['reserve','预订','/rɪˈzɜːrv/'],
      ['resist','抵抗','/rɪˈzɪst/'],
      ['resolve','解决','/rɪˈzɒlv/'],
      ['resource','资源','/rɪˈsɔːrs/'],
      ['respond','回应','/rɪˈspɒnd/'],
      ['responsible','有责任的','/rɪˈspɒnsəbl/'],
      ['restore','恢复','/rɪˈstɔːr/'],
      ['restrict','限制','/rɪˈstrɪkt/'],
      ['reveal','揭示','/rɪˈviːl/'],
      ['revolution','革命','/ˌrevəˈluːʃn/'],
      ['rural','农村的','/ˈrʊrəl/'],
      ['sacrifice','牺牲','/ˈsækrɪfaɪs/'],
      ['satisfy','满足','/ˈsætɪsfaɪ/'],
      ['schedule','时间表','/ˈʃedjuːl/'],
      ['security','安全','/sɪˈkjʊrəti/'],
      ['senior','高级的','/ˈsiːniər/'],
      ['sensitive','敏感的','/ˈsensətɪv/'],
      ['separate','分开','/ˈsepəreɪt/'],
      ['severe','严重的','/sɪˈvɪr/'],
      ['signal','信号','/ˈsɪɡnəl/'],
      ['significant','重要的','/sɪɡˈnɪfɪkənt/'],
      ['similar','相似的','/ˈsɪmələr/'],
      ['source','来源','/sɔːrs/'],
      ['specific','具体的','/spəˈsɪfɪk/'],
      ['stable','稳定的','/ˈsteɪbl/'],
      ['standard','标准','/ˈstændərd/'],
      ['status','地位','/ˈsteɪtəs/'],
      ['strategy','战略','/ˈstrætədʒi/'],
      ['strength','力量','/streŋθ/'],
      ['structure','结构','/ˈstrʌktʃər/'],
      ['submit','提交','/səbˈmɪt/'],
      ['succeed','成功','/səkˈsiːd/'],
      ['sufficient','足够的','/səˈfɪʃnt/'],
      ['suggest','建议','/səˈdʒest/'],
      ['summarize','总结','/ˈsʌməraɪz/'],
      ['support','支持','/səˈpɔːrt/'],
      ['suppose','假设','/səˈpoʊz/'],
      ['surround','包围','/səˈraʊnd/'],
      ['survive','生存','/sərˈvaɪv/'],
      ['suspect','怀疑','/səˈspekt/'],
      ['symbol','象征','/ˈsɪmbl/'],
      ['sympathy','同情','/ˈsɪmpəθi/'],
      ['target','目标','/ˈtɑːrɡɪt/'],
      ['technique','技术','/tekˈniːk/'],
      ['technology','科技','/tekˈnɒlədʒi/'],
      ['temporary','暂时的','/ˈtempəreri/'],
      ['tendency','趋势','/ˈtendənsi/'],
      ['threaten','威胁','/ˈθretn/'],
      ['tolerate','容忍','/ˈtɒləreɪt/'],
      ['tradition','传统','/trəˈdɪʃn/'],
      ['transfer','转移','/trænsˈfɜːr/'],
      ['transform','改变','/trænsˈfɔːrm/'],
      ['tremendous','巨大的','/trəˈmendəs/'],
      ['trend','趋势','/trend/'],
      ['ultimate','最终的','/ˈʌltɪmət/'],
      ['undergo','经历','/ˌʌndərˈɡoʊ/'],
      ['unique','独特的','/juˈniːk/'],
      ['universe','宇宙','/ˈjuːnɪvɜːrs/'],
      ['urban','城市的','/ˈɜːrbən/'],
      ['urge','催促','/ɜːrdʒ/'],
      ['utilize','利用','/ˈjuːtɪlaɪz/'],
      ['various','各种各样的','/ˈveriəs/'],
      ['version','版本','/ˈvɜːrʒn/'],
      ['victim','受害者','/ˈvɪktɪm/'],
      ['virtual','虚拟的','/ˈvɜːrtʃuəl/'],
      ['virtue','美德','/ˈvɜːrtʃuː/'],
      ['visible','可见的','/ˈvɪzəbl/'],
      ['vision','视力','/ˈvɪʒn/'],
      ['vital','至关重要的','/ˈvaɪtl/'],
      ['volume','音量','/ˈvɒljuːm/'],
      ['welfare','福利','/ˈwelfer/'],
      ['widespread','广泛的','/ˈwaɪdspred/'],
      ['witness','目击者','/ˈwɪtnəs/'],
      ['yield','屈服','/jiːld/'],
    ];

    final featured = [
      ['abandon','放弃','/əˈbændən/','Never abandon your dreams.','电影《The Pursuit of Happyness》','永远不要放弃你的梦想。'],
      ['persist','坚持','/pərˈsɪst/','If you persist, you will succeed.','电影《The Pursuit of Happyness》','坚持下去就会成功。'],
      ['courage','勇气','/ˈkʌrɪdʒ/','Courage is not the absence of fear, but the triumph over it.','Nelson Mandela','勇气不是没有恐惧。'],
      ['believe','相信','/bɪˈliːv/','Believe you can and you are halfway there.','Theodore Roosevelt','相信你能行就是一半成功。'],
      ['miracle','奇迹','/ˈmɪrəkl/','Miracles happen every day.','电影《Forrest Gump》','奇迹每天都在发生。'],
      ['passion','热情','/ˈpæʃn/','The only way to do great work is to love what you do.','Steve Jobs','成就伟业唯一途径是热爱。'],
      ['impossible','不可能的','/ɪmˈpɒsəbl/','It always seems impossible until it is done.','Nelson Mandela','完成前一切看起来不可能。'],
      ['future','未来','/ˈfjuːtʃər/','The future belongs to those who believe in their dreams.','Eleanor Roosevelt','未来属于相信梦想的人。'],
      ['journey','旅程','/ˈdʒɜːrni/','A journey of a thousand miles begins with a single step.','Lao Tzu','千里之行始于足下。'],
      ['champion','冠军','/ˈtʃæmpiən/','A champion is someone who gets up when they cannot.','Jack Dempsey','冠军倒下了还能站起来。'],
      ['shine','闪耀','/ʃaɪn/','You are going to shine. Just give yourself time.','Taylor Swift','你会发光的，给自己时间。'],
      ['overcome','克服','/ˌoʊvərˈkʌm/','We shall overcome.','Martin Luther King Jr.','我们终将克服。'],
      ['genius','天才','/ˈdʒiːniəs/','Genius is 1% inspiration and 99% perspiration.','Thomas Edison','天才是1%灵感加99%汗水。'],
      ['opportunity','机会','/ˌɒpərˈtjuːnəti/','Opportunities do not happen. You create them.','Chris Grosser','机会不自己发生，你创造它们。'],
      ['freedom','自由','/ˈfriːdəm/','Freedom is not worth having without the freedom to make mistakes.','Mahatma Gandhi','没有犯错自由的自由不值拥有。'],
      ['struggle','奋斗','/ˈstrʌɡl/','The struggle you are in today develops strength for tomorrow.','Robert Tew','今天的奋斗培养明天的力量。'],
      ['dream','梦想','/driːm/','All our dreams can come true with courage.','Walt Disney','有勇气就能实现梦想。'],
      ['brave','勇敢','/breɪv/','You can be the bravest person.','电影《Creed》','你可以是最勇敢的人。'],
      ['hope','希望','/hoʊp/','Hope is a good thing, maybe the best of things.','电影《Shawshank Redemption》','希望是件好事。'],
      ['excellence','卓越','/ˈeksələns/','Excellence is not an act, but a habit.','Aristotle','卓越不是行为，是习惯。'],
      ['risk','风险','/rɪsk/','The biggest risk is not taking any risk.','Mark Zuckerberg','最大风险是不冒险。'],
      ['determination','决心','/dɪˌtɜːrmɪˈneɪʃn/','It is not that I am so smart, it is just that I stay with problems longer.','Albert Einstein','非我聪明，只是坚持更久。'],
      ['worthy','值得的','/ˈwɜːrði/','You are worthy of all the good things.','Ed Sheeran','你值得所有美好。'],
      ['destiny','命运','/ˈdestəni/','Life is like a box of chocolates.','电影《Forrest Gump》','人生像一盒巧克力。'],
      ['imagine','想象','/ɪˈmædʒɪn/','You may say I am a dreamer, but I am not the only one.','John Lennon','你可能说我是梦想家但不唯一。'],
    ];

    final batch = db.batch();
    for (final w in basic) {
      batch.insert('words', {
        'username': '_seed_', 'english': w[0], 'chinese': w[1], 'phonetic': w[2],
        'quote': '', 'quoteSource': '', 'quoteChinese': '', 'status': 'unlearned',
      });
    }
    for (final w in featured) {
      batch.insert('words', {
        'username': '_seed_', 'english': w[0], 'chinese': w[1], 'phonetic': w[2],
        'quote': w[3], 'quoteSource': w[4], 'quoteChinese': w[5], 'status': 'unlearned',
      });
    }
    await batch.commit(noResult: true);
    await db.insert('stats', {'username': '_seed_'});
  }

  // ======= User operations =======
  Future<bool> registerUser(String username, String password) async {
    final db = await database;
    try {
      await db.insert('users', {'username': username, 'password': password});
      // Copy seed words to user
      final seeds = await db.query('words', where: 'username = ?', whereArgs: ['_seed_']);
      final batch = db.batch();
      for (final s in seeds) {
        batch.insert('words', {
          'username': username, 'english': s['english'], 'chinese': s['chinese'],
          'phonetic': s['phonetic'], 'quote': s['quote'], 'quoteSource': s['quoteSource'],
          'quoteChinese': s['quoteChinese'], 'status': 'unlearned',
        });
      }
      await batch.commit(noResult: true);
      await db.insert('stats', {'username': username});
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> loginUser(String username, String password) async {
    final db = await database;
    final result = await db.query('users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    return result.isNotEmpty;
  }

  // ======= Word operations =======
  Future<List<Map<String, dynamic>>> getUserWords(String username) async {
    final db = await database;
    return await db.query('words', where: 'username = ?', whereArgs: [username], orderBy: 'english');
  }

  Future<List<Map<String, dynamic>>> getUnlearnedWords(String username) async {
    final db = await database;
    return await db.query('words',
      where: "username = ? AND status != 'mastered'",
      whereArgs: [username],
      orderBy: 'lastStudied ASC',
    );
  }

  Future<void> updateWordStatus(String username, String english, String status) async {
    final db = await database;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (status == 'mastered') {
      await db.update('words',
        {'status': status, 'lastStudied': now, 'masteredAt': now},
        where: 'username = ? AND english = ?',
        whereArgs: [username, english],
      );
    } else {
      await db.update('words',
        {'status': status, 'lastStudied': now},
        where: 'username = ? AND english = ?',
        whereArgs: [username, english],
      );
    }
  }

  Future<bool> addWord(String username, String english, String chinese,
      [String phonetic = '', String quote = '', String quoteSource = '', String quoteChinese = '']) async {
    final db = await database;
    final exists = await db.query('words',
      where: 'username = ? AND english = ?',
      whereArgs: [username, english],
    );
    if (exists.isNotEmpty) return false;
    await db.insert('words', {
      'username': username, 'english': english, 'chinese': chinese,
      'phonetic': phonetic, 'quote': quote, 'quoteSource': quoteSource,
      'quoteChinese': quoteChinese, 'status': 'unlearned',
    });
    return true;
  }

  Future<void> resetUserWords(String username) async {
    final db = await database;
    await db.update('words',
      {'status': 'unlearned', 'lastStudied': null, 'masteredAt': null},
      where: 'username = ?', whereArgs: [username],
    );
  }

  // ======= Stats operations =======
  Future<Map<String, dynamic>> getUserStats(String username) async {
    final db = await database;
    final results = await db.query('stats', where: 'username = ?', whereArgs: [username]);
    if (results.isEmpty) {
      await db.insert('stats', {'username': username});
      return {'dailyRecords': '{}', 'streak': 0, 'dailyGoal': 20};
    }
    return results.first;
  }

  Future<void> updateDailyRecord(String username, String date, int count, int duration) async {
    final db = await database;
    final stats = await getUserStats(username);
    String records = stats['dailyRecords'] as String? ?? '{}';
    Map<String, dynamic> map;
    try {
      map = Map<String, dynamic>.from(
        records.isNotEmpty ? (records as dynamic) : {}
      );
    } catch (_) {
      map = {};
    }
    if (!map.containsKey(date)) map[date] = {'count': 0, 'duration': 0};
    map[date]['count'] = (map[date]['count'] ?? 0) + count;
    map[date]['duration'] = (map[date]['duration'] ?? 0) + duration;

    // Calculate streak
    int streak = 0;
    final now = DateTime.now();
    for (int i = 0; i < 365; i++) {
      final d = now.subtract(Duration(days: i));
      final k = '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
      if (map.containsKey(k) && (map[k]['count'] ?? 0) > 0) {
        streak++;
      } else if (i > 0) {
        break;
      }
    }

    await db.update('stats',
      {'dailyRecords': map.toString(), 'streak': streak},
      where: 'username = ?', whereArgs: [username],
    );
  }

  Future<void> updateDailyGoal(String username, int goal) async {
    final db = await database;
    await db.update('stats', {'dailyGoal': goal},
      where: 'username = ?', whereArgs: [username],
    );
  }
}
