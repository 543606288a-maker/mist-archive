import {
  ClueDef,
  DeductionDef,
  EndingDef,
  EventNodeDef,
  GameContent,
  MotiveDef,
  SceneDef,
  SuspectDef
} from '../model/ContentModels';

/**
 * 《迷雾档案》全部静态内容。
 * 事件节点 14 个（13 个可调查热点 + 1 个对话后续节点），线索 6 条，推理验证 3 条，结局 2 个。
 */

const SCENES: SceneDef[] = [
  {
    id: 'hall',
    name: '校史馆·序厅',
    subtitle: '校庆前夜 · 善本失踪',
    description: '玻璃展柜里只剩一只空托架。冷白灯光下，灰尘与谎言一样安静。',
    accent: '#D4A64A',
    icon: '🏛',
    eventIds: ['hall_intro', 'hall_box', 'hall_sign', 'hall_linwan', 'hall_prize', 'hall_shen']
  },
  {
    id: 'basement',
    name: '旧图书馆·地下闭架区',
    subtitle: '潮气与旧纸堆',
    description: '铁皮书架一直延伸到黑暗里，墙角的水渍像一张没写完的地图。',
    accent: '#4FA3A5',
    icon: '📚',
    eventIds: ['base_chen', 'base_keycabinet', 'base_archive', 'base_zhou']
  },
  {
    id: 'belltower',
    name: '钟楼·顶层播音室',
    subtitle: '能俯视校史馆侧门的窗口',
    description: '老式录音机、落灰的播音稿，还有一扇正对校史馆侧门的窗。',
    accent: '#9B7BD4',
    icon: '🕰',
    eventIds: ['bell_entry', 'bell_tape', 'bell_log']
  }
];

const CLUES: ClueDef[] = [
  {
    id: 'clue_box',
    name: '展柜锁扣的划痕',
    source: '校史馆·序厅 / 展柜',
    summary: '“撬痕”是从内侧向外补划的，锁芯有原装钥匙转动过的亮痕。',
    detail: '展柜玻璃没有碎，浮灰完整。锁扣上的新鲜划痕起笔深、收笔浅，方向由内侧向外；锁芯里留有原装钥匙转动过的亮痕。结论：有人用钥匙正常开柜后，伪造了失窃现场。',
    icon: '🔐',
    tag: '物证'
  },
  {
    id: 'clue_sign',
    name: '签到簿被撕的残页',
    source: '校史馆·序厅 / 来宾签到簿',
    summary: '桌缝残留页边的压痕写着“周启　21:15　离馆”。',
    detail: '签到簿 21:00—21:30 的页面被撕走，撕口很新。桌缝里卡着一小截页边，钢笔压痕清晰可辨：“周启　21:15　离馆”。周启闭馆后仍在场，并试图掩盖逗留记录。',
    icon: '📄',
    tag: '书证'
  },
  {
    id: 'clue_key',
    name: '备用钥匙登记本',
    source: '旧图书馆·地下值班室 / 钥匙柜',
    summary: '21:05 沈砚借出展柜备用钥匙，23:10 归还；林晚 20:40 已归还。',
    detail: '《钥匙借用登记本》记录：林晚 20:40 归还备用钥匙；21:05 借出展柜备用钥匙一把，借用人沈砚；23:10 归还。昨晚备用钥匙只到过沈砚一个人手里。',
    icon: '🔑',
    tag: '书证'
  },
  {
    id: 'clue_gate',
    name: '侧门放行登记',
    source: '旧图书馆·地下值班室 / 陈伯',
    summary: '21:20 沈砚刷备用卡开侧门，21:45 一辆修复中心厢式车离校。',
    detail: '陈伯的《夜间放行登记簿》记录：21:45 一辆省古籍修复中心厢式车从校史馆侧门离开，签字人是沈砚，备注“校庆展品维护”。门禁记录显示沈砚的备用卡在 21:20 开启过侧门。',
    icon: '🚪',
    tag: '书证'
  },
  {
    id: 'clue_photo',
    name: '受潮的明刻本与回执',
    source: '旧图书馆·地下闭架区 / A-03 档案箱',
    summary: '半年前善本已受潮发霉；沈砚签下的修复托付单被压在箱底，押金“待筹”。',
    detail: 'A-03 档案箱里有一张半年前的照片：展柜中的明刻本边角已明显受潮发霉。压在最底部的《古籍修复托付单》显示：委托人为沈砚，受理方为省古籍修复中心，押金一栏写着“待筹”。',
    icon: '🖼',
    tag: '物证'
  },
  {
    id: 'clue_tape',
    name: '播音室的旧磁带',
    source: '钟楼·顶层播音室 / 旧录音机',
    summary: '沈砚在录音中说“校庆结束前一定送回来，押金我凑齐了”，周启质问他私自带文物出校。',
    detail: '旧录音机里残留一盒磁带。沈砚：“……校庆结束前一定送回来，押金我凑齐了。”周启：“您这是私自带文物出校！万一出了事，谁担得起？”这是证明善本去向与沈砚动机的直接证据。',
    icon: '📼',
    tag: '视听资料'
  }
];

const EVENTS: EventNodeDef[] = [
  {
    id: 'hall_intro',
    sceneId: 'hall',
    hotspotTitle: '沈砚老师',
    hotspotSubtitle: '校史馆负责人 · 委托人',
    icon: '🗣',
    type: 'story',
    speaker: '沈砚',
    paragraphs: [
      '校庆前夜，校史馆镇馆之宝——明刻本《雾江书院志》不翼而飞。展柜玻璃完好，锁扣上却有一道新鲜划痕。',
      '负责老师沈砚把你叫到序厅，压低声音：“校庆就在后天。报警、上报，学校都丢不起这个人。你是校报最有名的‘学生侦探’，帮我在校庆前把书找回来。”',
      '他把一张临时门禁卡推到你面前：“旧图书馆地下室和钟楼的权限都开通了。查到了，先告诉我一个人。”'
    ],
    repeatParagraphs: [
      '沈砚站在空展柜旁，手指无意识地敲着展台：“有发现了吗？记得，先告诉我一个人。”'
    ],
    repeatable: true,
    choices: [
      {
        id: 'intro_ask',
        text: '先问：善本最后一次清点是什么时候？',
        outcome: '沈砚几乎没有迟疑：“昨天闭馆前我亲自检查过，那时它还在展柜里。”他回答得太快了，像早就准备好了答案。',
        setFlags: ['asked_last_seen'],
        unlockScenes: ['basement', 'belltower'],
        completes: true
      },
      {
        id: 'intro_take',
        text: '不多问，接过门禁卡开始勘查',
        outcome: '你接过门禁卡。卡面还带着体温，沈砚却已经转过身去，望着空展柜出神。',
        unlockScenes: ['basement', 'belltower'],
        completes: true
      }
    ]
  },
  {
    id: 'hall_box',
    sceneId: 'hall',
    hotspotTitle: '展柜',
    hotspotSubtitle: '空托架与一道划痕',
    icon: '🔍',
    type: 'inspect',
    speaker: '',
    paragraphs: [
      '展柜里只剩一只空绒布托架。玻璃没有碎，柜门也没有被整体搬动的痕迹。',
      '锁扣上有一道新鲜的金属划痕，像是被人撬过；可奇怪的是，柜门玻璃上的浮灰完好无损。'
    ],
    repeatParagraphs: ['展柜已经被你仔细检查过了，锁扣上的划痕在灯光下泛着冷光。'],
    choices: [
      {
        id: 'box_check',
        text: '蹲下来，对着光细看锁芯与灰尘',
        outcome: '划痕起笔深、收笔浅，方向是从内侧向外——这是开柜之后补上的“撬痕”。锁芯里还有原装钥匙转动过的亮痕。有人用钥匙正常开柜，再伪造了失窃现场。',
        clueId: 'clue_box',
        completes: true
      },
      {
        id: 'box_wait',
        text: '先记下位置，回头再来细看',
        outcome: '你退后一步，把展柜的样子记在心里。',
        completes: false
      }
    ]
  },
  {
    id: 'hall_sign',
    sceneId: 'hall',
    hotspotTitle: '来宾签到簿',
    hotspotSubtitle: '被撕走的一页',
    icon: '📖',
    type: 'inspect',
    speaker: '',
    paragraphs: [
      '展柜旁的来宾桌上摊着一本签到簿，昨晚校庆预展的来宾都在这上面签到。',
      '你翻开时，21:00 到 21:30 之间的那一页不见了，撕口很新，纸页边缘还留着毛茬。'
    ],
    repeatParagraphs: ['签到簿摊在原处，被撕走的那一页始终没有出现。'],
    choices: [
      {
        id: 'sign_trace',
        text: '借着台灯，检查桌缝与残页压痕',
        outcome: '桌缝里卡着一小截页边，上面留着钢笔压痕：“周启　21:15　离馆”。有人撕走了 21 点后的签到页——而周启，闭馆时根本没走。',
        clueId: 'clue_sign',
        setFlags: ['sign_seen'],
        completes: true
      },
      {
        id: 'sign_wait',
        text: '先拍下撕口，去问问林晚',
        outcome: '你拍下撕口，决定先听听别人怎么说。',
        completes: false
      }
    ]
  },
  {
    id: 'hall_linwan',
    sceneId: 'hall',
    hotspotTitle: '林晚',
    hotspotSubtitle: '文学社社长 · 学生讲解员',
    icon: '💬',
    type: 'dialogue',
    speaker: '林晚',
    paragraphs: [
      '林晚正在展柜旁收拾散落的讲解稿。她是昨晚预展的讲解员，也是展柜备用钥匙的日常保管人。',
      '“我真的没有拿。”她攥着稿纸，指节发白，“昨晚 20:40 我就把钥匙交回值班室钥匙柜了，陈伯可以作证。”'
    ],
    repeatParagraphs: ['林晚低头整理讲解稿，没有再抬头看你。'],
    choices: [
      {
        id: 'lin_trust',
        text: '相信她，请她再回忆昨晚的细节',
        outcome: '林晚松了口气：“钥匙柜只有沈老师有总钥匙。而且……21 点以后我看见沈老师又折回序厅，说是有东西落下了。”她想了想，又补了一句：“周启昨晚好像一直没走。”',
        setFlags: ['lin_trust'],
        completes: true
      },
      {
        id: 'lin_accuse',
        text: '质问她：钥匙只有你有，你怎么解释？',
        outcome: '林晚脸色一下白了：“你怀疑我？”她别过脸，声音发冷：“那你去找周启。昨晚闭馆了他还赖着不走，签到簿上写得清清楚楚。”',
        setFlags: ['lin_hostile', 'zhou_hint'],
        alertDelta: 1,
        completes: true
      },
      {
        id: 'lin_later',
        text: '先不表态，去别处看看',
        outcome: '你点点头，没有接话。',
        completes: false
      }
    ]
  },
  {
    id: 'hall_prize',
    sceneId: 'hall',
    hotspotTitle: '展品介绍牌',
    hotspotSubtitle: '《雾江书院志》明刻本',
    icon: '🏷',
    type: 'inspect',
    speaker: '',
    paragraphs: [
      '介绍牌上写着：《雾江书院志》明刻本，馆藏一级文物，校庆期间首次公开展出。',
      '牌子右下角有一行不起眼的小字：“半年前因展厅湿度超标，曾短暂撤展养护”。你伸手摸了摸墙角，指尖有一点返潮的凉意。'
    ],
    repeatParagraphs: ['介绍牌上的小字你已经记下了：“半年前因展厅湿度超标，曾短暂撤展养护”。'],
    choices: [
      {
        id: 'prize_note',
        text: '把这行小字记进调查手记',
        outcome: '“湿度超标”……古籍最怕受潮。如果善本在半年前就出了问题，昨晚的“失窃”也许不只是失窃。',
        setFlags: ['humidity_hint'],
        completes: true
      },
      {
        id: 'prize_skip',
        text: '觉得只是普通说明，转身离开',
        outcome: '你没有多想。',
        completes: true
      }
    ]
  },
  {
    id: 'hall_shen',
    sceneId: 'hall',
    hotspotTitle: '沈砚老师（试探）',
    hotspotSubtitle: '他似乎在观察你的一举一动',
    icon: '🎭',
    type: 'dialogue',
    speaker: '沈砚',
    requiresCluesAny: ['clue_box', 'clue_sign', 'clue_key', 'clue_gate', 'clue_photo'],
    lockedText: '沈砚摆摆手：“先去看看现场吧，有发现再来告诉我。”现在去试探他，还太早。',
    paragraphs: [
      '沈砚站在序厅门口，目光不时扫向你手里的记录本，像是在等你先开口。'
    ],
    repeatParagraphs: ['沈砚靠在门边，似乎并不想和你多谈。'],
    choices: [
      {
        id: 'shen_probe',
        text: '旁敲侧击：“省古籍修复中心最近是不是很忙？”',
        outcome: '沈砚的手指在门框上停顿了一拍，随即笑道：“学生记者还关心这个？”他转身走进办公室。你感觉他已经开始提防你了。',
        setFlags: ['shen_wary'],
        alertDelta: 1,
        completes: true
      },
      {
        id: 'shen_report',
        text: '只汇报无关紧要的进展，先不摊牌',
        outcome: '你挑了几处无关紧要的细节告诉他。沈砚点点头，看不出喜怒。',
        setFlags: ['reported'],
        completes: true
      },
      {
        id: 'shen_later',
        text: '暂时不与他交谈',
        outcome: '你转身离开。',
        completes: false
      }
    ]
  },
  {
    id: 'base_chen',
    sceneId: 'basement',
    hotspotTitle: '陈伯',
    hotspotSubtitle: '夜班保安 · 值班室',
    icon: '👮',
    type: 'dialogue',
    speaker: '陈伯',
    paragraphs: [
      '值班室的旧电视闪着雪花。陈伯见你亮出临时门禁卡，嘟囔道：“又是沈老师叫来的人？昨晚折腾到半夜还不够？”',
      '他面前摊着一本卷了边的《夜间放行登记簿》。'
    ],
    repeatParagraphs: ['陈伯摆摆手：“该说的我都说了，登记簿上写得清清楚楚。”'],
    choices: [
      {
        id: 'chen_help',
        text: '帮陈伯把登记簿捋平，顺势问昨晚的车辆',
        outcome: '陈伯翻开一页：“喏，21:45，一辆省古籍修复中心的厢式车从侧门走的。沈老师签的字，说是‘校庆展品维护’。他还嫌我登记麻烦，自己刷卡开的侧门，记录上写着 21:20。”你把这一页记了下来。',
        clueId: 'clue_gate',
        setFlags: ['chen_friendly'],
        completes: true
      },
      {
        id: 'chen_direct',
        text: '直接问：昨晚 21 点后谁开过侧门？',
        outcome: '陈伯斜你一眼，还是答了：“沈老师呗。21:20 他拿备用卡开了侧门，21:45 放走一辆修复中心的厢式车，说是展品维护。”他顿了顿，“你是来查书的吧？我可什么都没看见。”',
        clueId: 'clue_gate',
        completes: true
      },
      {
        id: 'chen_look',
        text: '先看看值班室的摆放',
        outcome: '值班室不大，墙上挂着一排钥匙柜的钩子，最上一格挂着一把黄铜锁。',
        setFlags: ['saw_keycabinet'],
        completes: false
      }
    ]
  },
  {
    id: 'base_keycabinet',
    sceneId: 'basement',
    hotspotTitle: '值班室钥匙柜',
    hotspotSubtitle: '上锁的登记本',
    icon: '🔑',
    type: 'inspect',
    speaker: '',
    requiresAnyFlag: ['lin_trust', 'lin_hostile', 'sign_seen', 'zhou_hint', 'saw_keycabinet'],
    lockedText: '钥匙柜挂着锁，直接撬开肯定不行。得先找到一个能名正言顺翻看它的理由——先去问问林晚，或者查清签到簿的事。',
    paragraphs: [
      '钥匙柜最上层挂着一把黄铜锁，锁扣上贴着标签：“展柜备用钥匙”。旁边钉着一本《钥匙借用登记本》。'
    ],
    repeatParagraphs: ['钥匙柜里的登记本你已经核对过了。'],
    choices: [
      {
        id: 'key_check',
        text: '取下登记本，逐行核对昨晚的记录',
        outcome: '登记本上写得清清楚楚：21:05　借出展柜备用钥匙一把（借用人：沈砚）；23:10　归还。林晚 20:40 归还钥匙的记录也在上一行。昨晚备用钥匙只到过一个人手里——沈砚。',
        clueId: 'clue_key',
        setFlags: ['key_found'],
        completes: true
      },
      {
        id: 'key_later',
        text: '先只记下锁的位置',
        outcome: '你记下钥匙柜的位置，打算回头再查。',
        completes: false
      }
    ]
  },
  {
    id: 'base_archive',
    sceneId: 'basement',
    hotspotTitle: '闭架 A-03 档案箱',
    hotspotSubtitle: '贴着“待销毁”的旧纸箱',
    icon: '📦',
    type: 'inspect',
    speaker: '',
    requiresFlags: ['key_found'],
    lockedText: '档案箱上贴着一张泛黄的索引签：“A-03　修复资料　待销毁”。这个编号你似乎在值班室的某本登记册上见过——先去钥匙柜查清楚。',
    paragraphs: [
      '按照登记本扉页上的潦草编号，你在闭架区最深处找到了 A-03 档案箱。箱口积灰很厚，锁扣却是新近撬开的。',
      '箱子里躺着一只牛皮纸袋：一张半年前的照片，和一份被压在底部的回执。'
    ],
    repeatParagraphs: ['A-03 档案箱里的牛皮纸袋已经空了，只剩几粒受潮结块的干燥剂。'],
    choices: [
      {
        id: 'archive_open',
        text: '打开牛皮纸袋，仔细查看照片与回执',
        outcome: '照片里，半年前还在展出的明刻本边角已经泛黑发霉；回执单上印着“省古籍修复中心·古籍抢救性修复托付单”，委托人一栏是沈砚的签名，押金写着“待筹”。原来善本半年前就受了潮，而有人把修复材料压了下来。',
        clueId: 'clue_photo',
        completes: true
      },
      {
        id: 'archive_later',
        text: '先合上箱子，记下位置',
        outcome: '你把手套上的灰拍掉，决定稍后再来。',
        completes: false
      }
    ]
  },
  {
    id: 'base_zhou',
    sceneId: 'basement',
    hotspotTitle: '周启',
    hotspotSubtitle: '摄影社成员 · 缩在书架后的身影',
    icon: '📷',
    type: 'dialogue',
    speaker: '周启',
    repeatable: true,
    paragraphs: [
      '闭架区尽头的书架后传出一声轻响。周启正把一台单反往包里塞，看见你，动作僵在半空。',
      '“我……我来找昨晚落下的胶片。”他避开你的视线，“昨晚我在校史馆拍校庆宣传照，很早就走了。”'
    ],
    repeatParagraphs: [
      '周启靠在书架边，脚尖不停点地。他知道的显然不止这些。'
    ],
    choices: [
      {
        id: 'zhou_press',
        text: '【出示签到簿残页】“你 21:15 才离馆，为什么撕掉记录？”',
        outcome: '周启的脸涨得通红：“不是我撕的！……好吧，是我撕的。可我只是不想让社团知道我在馆里待到那么晚！”他压低声音，“我看见了别的事。但我不想惹麻烦。”',
        requiresClue: 'clue_sign',
        setFlags: ['zhou_pressed'],
        completes: false
      },
      {
        id: 'zhou_promise',
        text: '承诺保密：“只要你讲实话，撕页的事我不会公开。”',
        outcome: '周启盯了你几秒，终于卸下防备：“……你先跟我来，别站在走廊上。”',
        requiresClue: 'clue_sign',
        excludeFlags: ['zhou_ally', 'zhou_hostile'],
        setFlags: ['zhou_ally'],
        removeFlags: ['zhou_pressed'],
        nextEventId: 'zhou_truth',
        completes: true
      },
      {
        id: 'zhou_threaten',
        text: '施压：“你不说，我现在就去报告学工处。”',
        outcome: '周启冷笑一声，把背包甩到肩上：“那你去告吧。”他撞开你的肩膀走远。这下事情恐怕很快会传到沈砚耳朵里。',
        requiresClue: 'clue_sign',
        excludeFlags: ['zhou_ally', 'zhou_hostile'],
        alertDelta: 1,
        setFlags: ['zhou_hostile'],
        completes: true
      },
      {
        id: 'zhou_mediate',
        text: '请林晚来劝说周启',
        outcome: '林晚把周启拉到一边低声说了很久。周启终于走回来，把一把钥匙放在你手心：“磁带在钟楼的旧录音机里。别让林晚背锅。”',
        requiresFlags: ['lin_trust', 'zhou_hostile'],
        excludeFlags: ['zhou_ally'],
        setFlags: ['zhou_ally', 'got_bell_key'],
        removeFlags: ['zhou_hostile'],
        completes: true
      },
      {
        id: 'zhou_leave',
        text: '先不打扰他，转身离开',
        outcome: '你假装没看见，退出了闭架区。',
        completes: false
      }
    ]
  },
  {
    id: 'zhou_truth',
    sceneId: 'basement',
    hotspotTitle: '周启的证词',
    hotspotSubtitle: '楼梯拐角的坦白',
    icon: '📷',
    type: 'dialogue',
    speaker: '周启',
    paragraphs: [
      '周启把你带到楼梯拐角，确认四下无人，才开口：“昨晚 21 点多，我回校史馆取落下的闪光灯，正好看见沈老师推着一只银色恒温箱出来。”',
      '“他说善本受了潮，要赶在校庆前送去省古籍修复中心抢修，手续来不及批，让我千万别声张。我害怕，就把签到时自己那一页撕了。”',
      '他从口袋里掏出一把铜钥匙：“播音室旧录音机的磁带里有我昨晚和沈老师争执时录下的话。我没敢交给别人。”'
    ],
    repeatParagraphs: ['周启已经把所有知道的都告诉了你。'],
    choices: [
      {
        id: 'truth_promise',
        text: '答应替他保密，并收下钥匙',
        outcome: '你收下钥匙。周启松了口气：“钟楼顶层，门锁是老式的，钥匙往左拧两圈。”',
        setFlags: ['zhou_ally', 'got_bell_key'],
        completes: true
      },
      {
        id: 'truth_why',
        text: '追问他为什么不早点说出来',
        outcome: '“沈老师说书要是不见了，第一个被查的就是我们这些学生。”周启苦笑，“现在你知道了，我也算能睡个安稳觉。”他把钥匙塞到你手里。',
        setFlags: ['zhou_ally', 'got_bell_key'],
        completes: true
      }
    ]
  },
  {
    id: 'bell_entry',
    sceneId: 'belltower',
    hotspotTitle: '播音室的门与窗',
    hotspotSubtitle: '铁门虚掩，灰尘很厚',
    icon: '🚪',
    type: 'inspect',
    speaker: '',
    paragraphs: [
      '钟楼铁门“吱呀”一声打开。顶层播音室里飘着旧纸和磁带受潮的味道，老式录音机、落灰的播音稿，一切都像停在了很多年前。',
      '最里侧的窗户正对着校史馆侧门的装卸区，窗台积灰上有一道新鲜的手印。'
    ],
    repeatParagraphs: ['你站在窗边，校史馆侧门的装卸区尽收眼底。'],
    choices: [
      {
        id: 'entry_window',
        text: '走到窗边，看看楼下',
        outcome: '从这里能清楚地看到校史馆侧门，连车尾灯都逃不过。窗台把手位置有一枚被擦过的指印——昨晚有人在这里站了很久。',
        setFlags: ['saw_side_door'],
        completes: true
      },
      {
        id: 'entry_stairs',
        text: '先检查地上的脚印',
        outcome: '地面灰尘很厚，只有一条从门口通往录音机的脚印，鞋码不大。除此之外，没有第二个人上过楼。',
        setFlags: ['saw_stairs'],
        completes: true
      }
    ]
  },
  {
    id: 'bell_tape',
    sceneId: 'belltower',
    hotspotTitle: '旧录音机',
    hotspotSubtitle: '磁带仓里似乎还卡着一盒磁带',
    icon: '📼',
    type: 'inspect',
    speaker: '',
    requiresAnyFlag: ['zhou_ally'],
    lockedText: '你拨了拨录音机的磁带仓——空的，里面只剩一只空盒子。磁带被人拿走了。周启昨晚在钟楼拍过照，他也许知道什么。',
    maxAlert: 1,
    alertBlockedText: '你推开门，只见录音机被人砸塌在地上，磁带盒被整个拆走，连残片都没留下。——沈砚抢先一步动了手。',
    grantClueOnOpen: 'clue_tape',
    paragraphs: [
      '周启给的铜钥匙往左拧两圈，录音机的磁带仓“咔”地弹开，一盒磁带卡在里面。你按下播放键，沙沙的电流声后传来两个男人的声音。',
      '沈砚：“……校庆结束前一定送回来，押金我凑齐了。”',
      '周启：“您这是私自带文物出校！万一出了事，谁担得起？”',
      '磁带转到尽头，“咔哒”一声停住。'
    ],
    repeatParagraphs: ['磁带已经作为物证收好，录音里的对话你一字不落地记下了。'],
    choices: [
      {
        id: 'tape_keep',
        text: '把磁带收好，作为关键物证',
        outcome: '你小心地把磁带收好。这是目前最直接的证据。',
        completes: true
      },
      {
        id: 'tape_replay',
        text: '再倒回去听一遍周启的语气',
        outcome: '周启的声音在发抖，更像是在害怕，而不是在威胁。',
        completes: true
      }
    ]
  },
  {
    id: 'bell_log',
    sceneId: 'belltower',
    hotspotTitle: '广播排班表',
    hotspotSubtitle: '桌上的旧台历与检修单',
    icon: '📻',
    type: 'inspect',
    speaker: '',
    paragraphs: [
      '播音室桌上摊着一份《校庆广播排班表》，旁边夹着一张设备检修单。',
      '检修单上写着：昨晚 21:00—22:00　设备检修与宣传照补拍　负责人：周启。'
    ],
    repeatParagraphs: ['检修单上的名字和时间你已经抄进了手记。'],
    choices: [
      {
        id: 'log_copy',
        text: '抄下检修单上的时间与人名',
        outcome: '21:00—22:00，周启有正当理由待在钟楼。这和签到簿上的 21:15 并不矛盾，也解释了他为什么会把磁带落在广播室。',
        setFlags: ['schedule_seen'],
        completes: true
      },
      {
        id: 'log_glance',
        text: '只扫一眼，不多停留',
        outcome: '你记住了检修单上的名字。',
        setFlags: ['schedule_seen'],
        completes: true
      }
    ]
  }
];

const DEDUCTIONS: DeductionDef[] = [
  {
    id: 'ded_fake',
    order: 1,
    title: '伪造的失窃现场',
    question: '展柜没有遭到暴力破坏。选出两条能证明“有人用钥匙开柜后伪造现场”的线索。',
    requiredClues: ['clue_box', 'clue_key'],
    requiresDeductions: [],
    successText: '锁扣划痕由内向外、灰尘完整，说明有人正常开柜后补上了“撬痕”；而 21:05 借出备用钥匙的人正是沈砚。展柜失窃是伪造的。',
    failureHint: '提示：一条线索解释“划痕是怎么来的”，另一条解释“钥匙在谁手里”。'
  },
  {
    id: 'ded_witness',
    order: 2,
    title: '撕页的人不是盗贼',
    question: '周启撕掉了签到簿，但转移善本的另有其人。选出两条能还原他真实角色的线索。',
    requiredClues: ['clue_sign', 'clue_tape'],
    requiresDeductions: ['ded_fake'],
    successText: '签到簿残页证明周启 21:15 仍在馆内；磁带里他质问沈砚“私自带文物出校”，说明他是目击者，撕页只是为了掩盖自己晚归。',
    failureHint: '提示：签到簿说明他几点离开，磁带里的话说明他看见了什么。'
  },
  {
    id: 'ded_motive',
    order: 3,
    title: '一场私自送修',
    question: '沈砚为什么要把善本带出学校？选出两条能还原他动机与去向的线索。',
    requiredClues: ['clue_photo', 'clue_gate'],
    requiresDeductions: ['ded_witness'],
    successText: '半年前明刻本已经受潮发霉，沈砚压下了修复回执、自筹押金；21:20 他开侧门，21:45 修复中心的厢式车离校。他是在校庆前私自把善本送去抢修。',
    failureHint: '提示：一份材料说明“为什么要修”，另一份记录说明“书去了哪里”。'
  }
];

const SUSPECTS: SuspectDef[] = [
  {
    id: 'shen',
    name: '沈砚',
    role: '校史馆负责老师',
    desc: '委托人，掌握展柜备用钥匙与侧门权限'
  },
  {
    id: 'lin',
    name: '林晚',
    role: '文学社社长',
    desc: '日常保管展柜备用钥匙的学生讲解员'
  },
  {
    id: 'zhou',
    name: '周启',
    role: '摄影社成员',
    desc: '闭馆后仍滞留校史馆的拍摄者'
  },
  {
    id: 'chen',
    name: '陈伯',
    role: '夜班保安',
    desc: '负责校史馆与钟楼片区夜间放行'
  }
];

const MOTIVES: MotiveDef[] = [
  {
    id: 'repair',
    name: '为赶在校庆前私自送修',
    desc: '善本受潮，审批来不及，想先送修再悄悄送回'
  },
  {
    id: 'theft',
    name: '盗卖善本牟利',
    desc: '因押金债务铤而走险，将善本偷出售卖'
  },
  {
    id: 'hide',
    name: '恶作剧藏匿',
    desc: '为给校庆制造噱头，把善本藏起来开个玩笑'
  },
  {
    id: 'cover',
    name: '替他人顶罪',
    desc: '为了包庇真正的当事人而策划了这一切'
  }
];

const ENDINGS: EndingDef[] = [
  {
    id: 'ending_truth',
    title: '雾散见真章',
    subtitle: '结局一 · 真相结局',
    rank: 'S',
    accent: '#D4A64A',
    paragraphs: [
      '校庆说明会上，你把证据链一条条摆在众人面前：展柜划痕是从内侧补上的，备用钥匙登记本上只有沈砚的名字；周启撕页只是为了瞒下自己晚归，磁带里他质问的正是沈砚。',
      '半年前受潮的明刻本、被压下的修复回执、21:20 开启的侧门与 21:45 驶离的厢式车——沈砚终于低下头：修复审批赶不上校庆，他凑齐押金后私自把善本送去省古籍修复中心抢救，又伪造了失窃现场。',
      '省中心确认善本已完成抢救性修复，一周后返校展出。学校补上了文物出借审批的漏洞，林晚洗清了嫌疑，周启主动说明了撕页经过。',
      '雾散了。你合上采访本，写下最后一行字：“真相不是抓住一个人，而是让每一处疑点都有归处。”'
    ]
  },
  {
    id: 'ending_mist',
    title: '雾锁钟楼',
    subtitle: '结局二 · 遗憾结局',
    rank: 'B',
    accent: '#6B7A99',
    paragraphs: [
      '你的结论没能说服校庆筹备组。调查被匆匆叫停，校史馆的大门在你身后合上。',
      '校庆当天，《雾江书院志》没有出现在展柜里。流言比雾跑得更快：有人说善本被偷运出境，有人说它早已毁于一场大火，也有人说是学生记者为了出风头编造了一切。',
      '一周后，省古籍修复中心送回一册修复完成的明刻本。人们这才知道，善本确实被沈砚私自送出抢修——可你写下的那份调查报道，只能锁进抽屉，成为一份未完成的档案。',
      '钟楼的雾又浓了一层。下一次，也许你会把每一条线索看得更慢、更清楚。'
    ]
  }
];

export const GAME_CONTENT: GameContent = {
  title: '迷雾档案',
  tagline: '校庆前夜，镇馆之宝不翼而飞。',
  scenes: SCENES,
  clues: CLUES,
  events: EVENTS,
  deductions: DEDUCTIONS,
  suspects: SUSPECTS,
  motives: MOTIVES,
  endings: ENDINGS
};

interface TruthConditions {
  suspectId: string;
  motiveId: string;
  requiredEvidence: string[];
  requiredDeductions: string[];
  minCluesToJudge: number;
  maxAlertForTape: number;
}

/** 结局 A 的触发条件集中定义，便于测试与文档引用 */
export const TRUTH_CONDITIONS: TruthConditions = {
  suspectId: 'shen',
  motiveId: 'repair',
  requiredEvidence: ['clue_box', 'clue_tape'],
  requiredDeductions: ['ded_fake', 'ded_witness', 'ded_motive'],
  minCluesToJudge: 3,
  maxAlertForTape: 1
};