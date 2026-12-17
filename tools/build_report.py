# -*- coding: utf-8 -*-
"""生成《鸿蒙高级应用开发工程师认证-学号-姓名-期末大作业报告.docx》
用法：python tools/build_report.py [学号] [姓名] [github账号] [仓库链接]
未提供的字段保留【待填写】占位。
运行前请先完成 Git 提交，脚本会从 git log 读取真实 commit hash。
"""
import os
import subprocess
import sys
from pathlib import Path

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.table import WD_ALIGN_VERTICAL, WD_TABLE_ALIGNMENT
from docx.enum.text import WD_ALIGN_PARAGRAPH, WD_LINE_SPACING
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Cm, Pt, RGBColor

ROOT = Path(__file__).resolve().parent.parent
DIAG = ROOT / 'docs' / 'diagrams'

STUDENT_ID = sys.argv[1] if len(sys.argv) > 1 else '【待填写学号】'
STUDENT_NAME = sys.argv[2] if len(sys.argv) > 2 else '【待填写姓名】'
GITHUB_USER = sys.argv[3] if len(sys.argv) > 3 else '【待填写 GitHub 账号】'
REPO_URL = sys.argv[4] if len(sys.argv) > 4 else '【待填写 GitHub 仓库链接】'

OUT_NAME = '鸿蒙高级应用开发工程师认证-%s-%s-期末大作业报告.docx' % (STUDENT_ID if '待填写' not in STUDENT_ID else '学号', STUDENT_NAME if '待填写' not in STUDENT_NAME else '姓名')
OUT_PATH = ROOT / 'docs' / OUT_NAME
if '待填写' in STUDENT_ID or '待填写' in STUDENT_NAME:
    # 占位阶段保留老师要求的中文占位文件名，便于识别
    OUT_PATH = ROOT / 'docs' / '鸿蒙高级应用开发工程师认证-学号-姓名-期末大作业报告.docx'


def git_hash(prefix):
    try:
        out = subprocess.run(['git', 'log', '--format=%h %s'], cwd=str(ROOT), capture_output=True, text=True, encoding='utf-8').stdout
        for line in out.splitlines():
            parts = line.split(' ', 1)
            if len(parts) == 2 and parts[1].startswith(prefix):
                return parts[0]
    except Exception:
        pass
    return '（见 git log）'


C_INIT = git_hash('chore: 初始化')
C_MODEL = git_hash('feat(model,data)')
C_ENGINE = git_hash('feat(engine)')
C_PERSIST = git_hash('feat(persistence)')
C_UI = git_hash('feat(ui)')
C_APP = git_hash('feat(app)')
C_TEST = git_hash('test: 新增 29')

BODY_FONT = '宋体'
HEAD_FONT = '黑体'
WEST_FONT = 'Times New Roman'
CODE_FONT = 'Consolas'


def set_run_font(run, east=BODY_FONT, west=WEST_FONT, size=12, bold=False, color=None):
    run.font.name = west
    run.font.size = Pt(size)
    run.bold = bold
    if color is not None:
        run.font.color.rgb = RGBColor.from_string(color)
    rpr = run._element.get_or_add_rPr()
    rfonts = rpr.find(qn('w:rFonts'))
    if rfonts is None:
        rfonts = OxmlElement('w:rFonts')
        rpr.append(rfonts)
    rfonts.set(qn('w:ascii'), west)
    rfonts.set(qn('w:hAnsi'), west)
    rfonts.set(qn('w:eastAsia'), east)
    rfonts.set(qn('w:cs'), west)


def style_font(style, east, west, size, bold=False, color='000000'):
    style.font.name = west
    style.font.size = Pt(size)
    style.font.bold = bold
    style.font.color.rgb = RGBColor.from_string(color)
    rpr = style.element.get_or_add_rPr()
    rfonts = rpr.find(qn('w:rFonts'))
    if rfonts is None:
        rfonts = OxmlElement('w:rFonts')
        rpr.append(rfonts)
    rfonts.set(qn('w:ascii'), west)
    rfonts.set(qn('w:hAnsi'), west)
    rfonts.set(qn('w:eastAsia'), east)


def add_body(doc, text, bold_lead=None, indent=True, space_after=0, size=12):
    p = doc.add_paragraph()
    pf = p.paragraph_format
    pf.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
    pf.line_spacing_rule = WD_LINE_SPACING.MULTIPLE
    pf.line_spacing = 1.5
    pf.space_before = Pt(0)
    pf.space_after = Pt(space_after)
    if indent:
        pf.first_line_indent = Pt(size * 2)
    if bold_lead:
        r0 = p.add_run(bold_lead)
        set_run_font(r0, size=size, bold=True)
    r = p.add_run(text)
    set_run_font(r, size=size)
    return p


def add_h1(doc, text, page_break=True):
    p = doc.add_paragraph(style='Heading 1')
    p.paragraph_format.page_break_before = page_break
    p.paragraph_format.keep_with_next = True
    r = p.add_run(text)
    set_run_font(r, east=HEAD_FONT, size=16, bold=True, color='000000')
    return p


def add_h2(doc, text):
    p = doc.add_paragraph(style='Heading 2')
    p.paragraph_format.keep_with_next = True
    r = p.add_run(text)
    set_run_font(r, east=HEAD_FONT, size=14, bold=True, color='000000')
    return p


def add_h3(doc, text):
    p = doc.add_paragraph(style='Heading 3')
    p.paragraph_format.keep_with_next = True
    r = p.add_run(text)
    set_run_font(r, east=HEAD_FONT, size=12, bold=True, color='000000')
    return p


def shade_paragraph(p, fill):
    pPr = p._p.get_or_add_pPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'), fill)
    pPr.append(shd)


def add_code(doc, code, caption=None):
    if caption:
        cp = doc.add_paragraph()
        cp.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.LEFT
        cp.paragraph_format.space_before = Pt(4)
        cp.paragraph_format.space_after = Pt(2)
        cp.paragraph_format.keep_with_next = True
        cr = cp.add_run(caption)
        set_run_font(cr, size=10.5, bold=True)
    p = doc.add_paragraph()
    pf = p.paragraph_format
    pf.alignment = WD_ALIGN_PARAGRAPH.LEFT
    pf.line_spacing_rule = WD_LINE_SPACING.SINGLE
    pf.space_before = Pt(2)
    pf.space_after = Pt(6)
    pf.left_indent = Cm(0.3)
    pf.right_indent = Cm(0.1)
    shade_paragraph(p, 'F2F2F2')
    lines = code.strip('\n').split('\n')
    for i, line in enumerate(lines):
        r = p.add_run(line)
        set_run_font(r, east='宋体', west=CODE_FONT, size=8.5)
        if i < len(lines) - 1:
            r.add_break()
    return p


def add_caption(doc, text, keep_next=False):
    p = doc.add_paragraph()
    pf = p.paragraph_format
    pf.alignment = WD_ALIGN_PARAGRAPH.CENTER
    pf.line_spacing_rule = WD_LINE_SPACING.SINGLE
    pf.space_before = Pt(4 if not keep_next else 6)
    pf.space_after = Pt(6 if not keep_next else 2)
    pf.keep_with_next = keep_next
    r = p.add_run(text)
    set_run_font(r, size=10.5)
    return p


def add_figure(doc, path, caption, width_cm=15.5):
    p = doc.add_paragraph()
    p.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(6)
    p.paragraph_format.space_after = Pt(0)
    p.paragraph_format.keep_with_next = True
    run = p.add_run()
    run.add_picture(str(path), width=Cm(width_cm))
    add_caption(doc, caption)


def set_cell_bg(cell, fill):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'), fill)
    tcPr.append(shd)


def set_table_borders(table):
    tbl = table._tbl
    tblPr = tbl.tblPr
    borders = OxmlElement('w:tblBorders')
    for edge in ('top', 'left', 'bottom', 'right', 'insideH', 'insideV'):
        el = OxmlElement('w:' + edge)
        el.set(qn('w:val'), 'single')
        el.set(qn('w:sz'), '4')
        el.set(qn('w:space'), '0')
        el.set(qn('w:color'), '808080')
        borders.append(el)
    tblPr.append(borders)
    width = OxmlElement('w:tblW')
    width.set(qn('w:w'), '5000')
    width.set(qn('w:type'), 'pct')
    tblPr.append(width)


def mark_header_row(row):
    trPr = row._tr.get_or_add_trPr()
    hdr = OxmlElement('w:tblHeader')
    hdr.set(qn('w:val'), 'true')
    trPr.append(hdr)


def mark_row_cant_split(row):
    trPr = row._tr.get_or_add_trPr()
    cs = OxmlElement('w:cantSplit')
    cs.set(qn('w:val'), 'true')
    trPr.append(cs)


def add_table(doc, caption, headers, rows, widths_cm=None, font_size=10.5):
    add_caption(doc, caption, keep_next=True)
    table = doc.add_table(rows=1, cols=len(headers))
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = True
    set_table_borders(table)
    hdr_cells = table.rows[0].cells
    for i, h in enumerate(headers):
        hdr_cells[i].text = ''
        p = hdr_cells[i].paragraphs[0]
        p.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.line_spacing_rule = WD_LINE_SPACING.SINGLE
        p.paragraph_format.space_before = Pt(0)
        p.paragraph_format.space_after = Pt(0)
        p.paragraph_format.first_line_indent = Pt(0)
        r = p.add_run(h)
        set_run_font(r, size=font_size, bold=True)
        hdr_cells[i].vertical_alignment = WD_ALIGN_VERTICAL.CENTER
        set_cell_bg(hdr_cells[i], 'D9D9D9')
    mark_header_row(table.rows[0])
    mark_row_cant_split(table.rows[0])
    for row in rows:
        cells = table.add_row().cells
        for i, val in enumerate(row):
            cells[i].text = ''
            p = cells[i].paragraphs[0]
            p.paragraph_format.line_spacing_rule = WD_LINE_SPACING.SINGLE
            p.paragraph_format.space_before = Pt(1)
            p.paragraph_format.space_after = Pt(1)
            p.paragraph_format.first_line_indent = Pt(0)
            p.paragraph_format.left_indent = Pt(0)
            p.paragraph_format.right_indent = Pt(0)
            if i == 0:
                p.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.CENTER
            else:
                p.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.LEFT
            r = p.add_run(str(val))
            set_run_font(r, size=font_size)
            cells[i].vertical_alignment = WD_ALIGN_VERTICAL.CENTER
        mark_row_cant_split(table.rows[-1])
    if widths_cm:
        for row in table.rows:
            for i, w in enumerate(widths_cm):
                row.cells[i].width = Cm(w)
    # 表后留少量间距
    sp = doc.add_paragraph()
    sp.paragraph_format.space_before = Pt(0)
    sp.paragraph_format.space_after = Pt(0)
    sp.paragraph_format.line_spacing_rule = WD_LINE_SPACING.SINGLE
    sp.paragraph_format.line_spacing = Pt(6)
    return table


def add_toc(doc):
    p = doc.add_paragraph()
    pf = p.paragraph_format
    pf.alignment = WD_ALIGN_PARAGRAPH.LEFT
    pf.line_spacing_rule = WD_LINE_SPACING.SINGLE
    pf.space_before = Pt(0)
    pf.space_after = Pt(6)
    run = p.add_run()
    fld_begin = OxmlElement('w:fldChar')
    fld_begin.set(qn('w:fldCharType'), 'begin')
    instr = OxmlElement('w:instrText')
    instr.set(qn('xml:space'), 'preserve')
    instr.text = ' TOC \\o "1-2" \\h \\z \\u '
    fld_sep = OxmlElement('w:fldChar')
    fld_sep.set(qn('w:fldCharType'), 'separate')
    run._r.append(fld_begin)
    run._r.append(instr)
    run._r.append(fld_sep)
    r2 = p.add_run('目录将在打开文档时自动更新；若未更新，请右键选择“更新域”。')
    set_run_font(r2, size=12)
    fld_end = OxmlElement('w:fldChar')
    fld_end.set(qn('w:fldCharType'), 'end')
    r2._r.append(fld_end)


def add_page_number_footer(section):
    footer = section.footer
    footer.is_linked_to_previous = False
    p = footer.paragraphs[0]
    p.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = p.add_run()
    fld_begin = OxmlElement('w:fldChar')
    fld_begin.set(qn('w:fldCharType'), 'begin')
    instr = OxmlElement('w:instrText')
    instr.set(qn('xml:space'), 'preserve')
    instr.text = ' PAGE '
    fld_end = OxmlElement('w:fldChar')
    fld_end.set(qn('w:fldCharType'), 'end')
    run._r.append(fld_begin)
    run._r.append(instr)
    run._r.append(fld_end)
    set_run_font(run, size=9)
    sectPr = section._sectPr
    pg = OxmlElement('w:pgNumType')
    pg.set(qn('w:start'), '1')
    sectPr.append(pg)


def enable_update_fields(doc):
    settings = doc.settings.element
    uf = OxmlElement('w:updateFields')
    uf.set(qn('w:val'), 'true')
    settings.append(uf)


def build():
    doc = Document()

    # 页面设置：A4，四边 2.5 cm
    for s in doc.sections:
        s.page_width = Cm(21)
        s.page_height = Cm(29.7)
        s.top_margin = Cm(2.5)
        s.bottom_margin = Cm(2.5)
        s.left_margin = Cm(2.5)
        s.right_margin = Cm(2.5)

    # 样式
    normal = doc.styles['Normal']
    style_font(normal, BODY_FONT, WEST_FONT, 12)
    normal.paragraph_format.space_before = Pt(0)
    normal.paragraph_format.space_after = Pt(0)
    normal.paragraph_format.line_spacing_rule = WD_LINE_SPACING.MULTIPLE
    normal.paragraph_format.line_spacing = 1.5
    for name, size in (('Heading 1', 16), ('Heading 2', 14), ('Heading 3', 12)):
        st = doc.styles[name]
        style_font(st, HEAD_FONT, WEST_FONT, size, bold=True)
        st.paragraph_format.space_before = Pt(14 if name == 'Heading 1' else (11 if name == 'Heading 2' else 9))
        st.paragraph_format.space_after = Pt(6 if name == 'Heading 1' else (5 if name == 'Heading 2' else 4))
        st.paragraph_format.keep_with_next = True
        st.paragraph_format.line_spacing_rule = WD_LINE_SPACING.SINGLE

    # ============ 封面 ============
    p = doc.add_paragraph()
    p.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(60)
    p.paragraph_format.space_after = Pt(12)
    r = p.add_run('鸿蒙高级应用开发工程师认证')
    set_run_font(r, east=HEAD_FONT, size=22, bold=True)

    p = doc.add_paragraph()
    p.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(0)
    p.paragraph_format.space_after = Pt(36)
    r = p.add_run('期末大作业报告')
    set_run_font(r, east=HEAD_FONT, size=26, bold=True)

    p = doc.add_paragraph()
    p.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(10)
    p.paragraph_format.space_after = Pt(6)
    r = p.add_run('迷雾档案——校园线索推理与多结局探索 App')
    set_run_font(r, east=HEAD_FONT, size=17, bold=True)

    p = doc.add_paragraph()
    p.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(0)
    p.paragraph_format.space_after = Pt(54)
    r = p.add_run('选题：主题一（独立完成）')
    set_run_font(r, east='楷体', size=13)

    cover_items = [
        ('学　　　　号', STUDENT_ID),
        ('姓　　　　名', STUDENT_NAME),
        ('本人 GitHub 账号', GITHUB_USER),
        ('GitHub 仓库链接', REPO_URL),
        ('开 发 环 境', 'DevEco Studio 5.0.13.230 / HarmonyOS SDK 5.0.5(17)'),
        ('完 成 日 期', '2026 年 12 月'),
    ]
    for label, value in cover_items:
        p = doc.add_paragraph()
        p.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.CENTER
        p.paragraph_format.space_before = Pt(4)
        p.paragraph_format.space_after = Pt(4)
        p.paragraph_format.line_spacing_rule = WD_LINE_SPACING.MULTIPLE
        p.paragraph_format.line_spacing = 1.5
        r1 = p.add_run(label + '：')
        set_run_font(r1, east=HEAD_FONT, size=12, bold=True)
        r2 = p.add_run(value)
        set_run_font(r2, size=12)

    # ============ 目录（新节，不编页码） ============
    sec_toc = doc.add_section(WD_SECTION.NEW_PAGE)
    sec_toc.footer.is_linked_to_previous = False
    p = doc.add_paragraph()
    p.paragraph_format.alignment = WD_ALIGN_PARAGRAPH.CENTER
    p.paragraph_format.space_before = Pt(6)
    p.paragraph_format.space_after = Pt(16)
    r = p.add_run('目　　录')
    set_run_font(r, east=HEAD_FONT, size=16, bold=True)
    add_toc(doc)

    # ============ 正文（新节，页码从 1 开始） ============
    sec_body = doc.add_section(WD_SECTION.NEW_PAGE)
    add_page_number_footer(sec_body)

    # ---------- 1 项目基本信息 ----------
    add_h1(doc, '1 项目基本信息', page_break=False)
    add_h2(doc, '1.1 项目名称与选题')
    add_body(doc, '项目名称为“迷雾档案（Mist Archive）”，应用包名 com.mistarchive.app，选题为主题一“迷雾档案——校园线索推理与多结局探索 App”。本项目为独立完成，无组队成员，全部需求分析、设计、编码、测试与文档工作均由本人承担。')
    add_table(doc, '表1 项目基本信息表', ['项目', '内容'], [
        ['项目名称', '迷雾档案（Mist Archive）'],
        ['选题', '主题一：迷雾档案——校园线索推理与多结局探索 App'],
        ['完成方式', '独立完成（1 人），全部模块由本人设计、实现与集成'],
        ['应用包名', 'com.mistarchive.app'],
        ['开发工具', 'DevEco Studio 5.0.13.230，hvigor，ohpm'],
        ['SDK 与语言', 'HarmonyOS SDK 5.0.5(17)，ArkTS / ArkUI（Stage 模型）'],
        ['核心规模', '3 个场景、14 个事件节点、6 条线索、3 条推理链、4 名嫌疑人、4 种动机、2 个结局'],
        ['自动化测试', '29 条 Hypium 用例源码，经 Node 校验器执行同一份源码，29 条通过'],
        ['交付件', '工程源码、README、软件需求说明书、个人报告、Git 提交历史'],
    ], widths_cm=[3.2, 12.8])

    add_h2(doc, '1.2 GitHub 仓库与本人账号')
    add_body(doc, 'GitHub 仓库链接：' + REPO_URL + '；本人 GitHub 账号：' + GITHUB_USER + '。仓库按功能分多个提交保存了工程骨架、数据模型与剧情内容、推理引擎、持久化服务、界面视图、主入口、测试与文档，具体提交记录在第 4.8 节列出。若本报告中的账号或链接仍为占位符，请在提交前替换为真实信息。')

    add_h2(doc, '1.3 项目完成内容概述')
    add_body(doc, '应用已实现从接受委托、现场搜证、线索整理、推理验证到终局判断和结局展示的完整流程。业务逻辑采用“内容包 + 引擎 + 状态快照”的结构，界面层使用 ArkUI 声明式语法与多种状态装饰器，存档使用 Preferences 并带版本与校验和。工程已通过 hvigor assembleHap 构建并生成未签名 HAP 产物；29 条自动化用例在 Node 18 中执行同一份 Hypium 用例源码全部通过。受本机没有模拟器镜像和连接设备的限制，真实运行截图与录屏需要在模拟器或真机补拍，详见第 6 章。')

    # ---------- 2 系统整体架构 ----------
    add_h1(doc, '2 系统整体架构')
    add_h2(doc, '2.1 系统架构图')
    add_body(doc, '系统采用单 entry 模块内的分层架构，自上而下分为表现层、业务层、领域模型层、持久化层，并由系统能力与测试支撑层提供 UIAbility 生命周期、ArkUI 能力、Preferences 存储和 Hypium 用例执行环境。各层之间只通过明确的数据对象与方法调用交互，业务逻辑不依赖 ArkUI 组件与设备 API，因此可以在 Node 环境中直接执行测试。')
    add_figure(doc, DIAG / 'architecture.png', '图1 迷雾档案 App 系统整体架构图（全部模块由本人独立完成）')
    add_body(doc, '图 1 右侧“本人负责范围”标注了本人在项目中的职责。由于本项目为独立完成，架构图中的表现层、业务层、领域模型层、持久化层、系统能力接入以及测试脚本均由本人负责，不存在他人完成的模块。')

    add_h2(doc, '2.2 主要模块及相互关系')
    add_table(doc, '表2 系统主要模块与职责', ['层次/模块', '主要文件', '职责与相互关系'], [
        ['总控页面', 'pages/Index.ets', '持有 CaseEngine 与 @State 界面状态；调用引擎方法并刷新视图数据，每次成功后调用 SaveRepository.save；管理标题/调查/结局路由、事件弹层、线索浮层、结果横幅和重开确认弹窗'],
        ['业务视图', 'views/*.ets', '通过 @Prop 接收父组件传入的视图数据与回调；HomeView、InvestigateView、ClueBoardView、DeductionView、FinalJudgmentView、EndingView 分别承担标题、现场、线索板、推理、终局、结局'],
        ['通用组件', 'components/EventSheet.ets、ClueToast.ets、common/Theme.ets', '事件底部弹层与线索获得浮层，使用 TransitionEffect 与 animateTo 实现动效；Theme 提供深色调色板与度量'],
        ['推理引擎', 'engine/CaseEngine.ets', '业务核心；读取 data/GameContent.ets 的静态内容包，读写 model/GameState.ets 定义的状态，返回 model/GameViews.ets 中的视图对象；不依赖 UI'],
        ['内容包', 'data/GameContent.ets', '常量形式描述场景、事件、选项、线索、推理链、嫌疑人、动机、结局与真相条件 TRUTH_CONDITIONS'],
        ['领域模型', 'model/ContentModels.ets、GameState.ets、GameViews.ets', '定义内容结构、可序列化状态、视图 DTO 与 16 个操作错误码'],
        ['存档仓库', 'service/SaveRepository.ets', '单例；对页面提供 load/save/clear，屏蔽异常并返回 empty/ok/corrupted 状态；内部组合 SaveCodec 与 SaveStore'],
        ['编解码', 'service/SaveCodec.ets', 'serialize/deserialize/normalize/validateAgainstContent；使用版本号与 FNV-1a 校验和识别损坏与篡改'],
        ['存储实现', 'service/PreferencesSaveStore.ets、SaveStore.ets', 'PreferencesSaveStore 使用 @kit.ArkData 的 preferences 实现 SaveStore；MemorySaveStore 供测试与初始化失败降级使用'],
        ['应用入口', 'entryability/EntryAbility.ets', '设置深色模式；在 onWindowStageCreate 中先打开 Preferences 并绑定仓库，失败则绑定内存仓库，然后加载 pages/Index'],
    ], widths_cm=[2.8, 4.0, 9.2], font_size=10)

    add_h2(doc, '2.3 核心玩法流程')
    add_body(doc, '图 2 给出了场景解锁、线索获取、推理链顺序与双结局触发条件。序厅是起始场景，接受委托后开放序厅热点；通过搜证与人物对话获得线索与标记并解锁地下闭架区；在地下闭架区取得钥匙与登记信息、争取周启配合后解锁钟楼；钟楼录音机受打草惊蛇值约束，警觉值大于 1 时磁带被毁，玩家仍可通过林晚调解恢复周启线，但无法再获得磁带。三条推理链必须依次验证，终局判断同时校验指认对象、事件性质、关键物证与推理链四项条件。')
    add_figure(doc, DIAG / 'gameplay-flow.png', '图2 核心玩法流程与状态依赖图')

    # ---------- 3 个人模块设计 ----------
    add_h1(doc, '3 个人模块设计')
    add_body(doc, '本章按本人负责的整体模块说明功能、设计方案、核心数据结构、接口定义以及与其他模块的交互关系。')
    add_h2(doc, '3.1 功能设计')
    add_body(doc, '（1）调查与事件系统。玩家在调查页查看阶段进度、关键状态、场景与热点。热点可能处于可调查、已调查、条件未满足或已被毁四种状态。点击热点调用 CaseEngine.openEvent，首次进入时应用事件级效果（自动获得线索、写入标记、解锁场景）；事件内选项根据 requiresClue、requiresFlags、requiresAnyFlag 过滤，选择后依次结算线索、标记、场景解锁、打草惊蛇值、日志和后续事件。')
    add_body(doc, '（2）线索板与推理链。线索板展示全部 6 条线索，未获得线索显示锁定占位；点击卡片通过 @Observed 与 @ObjectLink 联动详情面板。推理页展示三条推理链的解锁、通过、失败状态，玩家从已持有线索中多选提交；引擎先校验前置推理链，再校验空选择与线索持有情况，最后比较集合是否完全一致，失败时区分缺失、无关和混合三种原因。')
    add_body(doc, '（3）终局与结局。终局页要求选择嫌疑人、事件性质与最多两份关键物证，提交前用 AlertDialog 二次确认。引擎按四个条件判定结局；真相结局为“雾散见真章”，否则进入“雾锁钟楼”并按优先级生成判定依据。结局页展示徽章、标题、依据、正文和统计信息，可重新调查或返回标题。')
    add_body(doc, '（4）自动存档与恢复。Index 在 bootstrap 阶段读取存档；每次成功操作、切换页签关键动作或终局后立即异步保存。存档记录 activeEventId，进程被回收后重新打开时，若存在进行中事件，页面直接恢复事件弹层；玩家主动关闭弹层则清空该字段。')

    add_h2(doc, '3.2 设计方案')
    add_body(doc, '业务层采用内容驱动与有限状态机结合的设计。剧情、选项、条件、效果和结局均写在 GameContent.ets 的常量对象中，CaseEngine 只实现通用规则解释与状态迁移，因此增删事件或调整条件不需要改动引擎与界面代码。引擎方法保持同步纯逻辑，时间函数可注入，便于测试中固定时钟；所有失败通过错误码和消息返回，不依赖异常控制流程。')
    add_body(doc, '状态管理遵循单向数据流：引擎内部持有唯一的 GameState，页面不直接修改它，而是调用引擎方法后通过 getState 取得深拷贝快照，再刷新 @State 字段驱动 UI 重绘。视图组件通过 @Prop 接收只读数据，通过回调把用户操作交回 Index；线索板使用 @Observed 修饰 ClueFocus，卡片和详情面板通过 @ObjectLink 共享同一焦点对象，避免为每个卡片单独维护选中状态。')
    add_body(doc, '持久化采用信封格式：业务状态序列化为 JSON 字符串作为 payload，外层记录 schemaVersion、savedAt 与 FNV-1a 校验和。读取时依次校验空内容、JSON 结构、信封字段、版本、校验和、状态结构以及内容 ID 合法性；normalize 在重建 GameState 时为后续版本新增的数组字段补默认值，使旧存档仍可读取。SaveRepository 作为单例统一处理异常并转换为三种状态，界面层无需编写 try/catch。')

    add_h2(doc, '3.3 核心数据结构')
    add_body(doc, '可持久化状态 GameState 的字段全部为字符串、数字、布尔或数组等可直接 JSON 序列化的类型，不使用 Map、Set 等结构。主要字段如表 3 所示。')
    add_table(doc, '表3 GameState 核心字段', ['字段', '类型', '含义'], [
        ['schemaVersion', 'number', '存档结构版本，当前为 1'],
        ['startedAt / updatedAt', 'number', '开局时间与最近更新时间（毫秒时间戳）'],
        ['currentSceneId', 'string', '当前所在场景 ID，初始为 hall'],
        ['unlockedScenes', 'string[]', '已解锁场景 ID 列表'],
        ['visitedEvents', 'string[]', '已完成的事件节点 ID 列表'],
        ['clues', 'string[]', '已获得线索 ID 列表'],
        ['flags', 'string[]', '剧情标记，如 intro_asked、lin_trust、zhou_ally 等'],
        ['deductions', 'string[]', '已验证通过的推理链 ID 列表'],
        ['deductionAttempts / deductionFailures', 'number', '有效推理提交次数与失败次数'],
        ['failedDeductionIds', 'string[]', '当前仍处于失败状态且尚未通过的推理链 ID'],
        ['blockedEvents', 'string[]', '因打草惊蛇被抢先破坏的事件节点 ID'],
        ['alertLevel', 'number', '打草惊蛇值，范围 0 至 3'],
        ['log', 'LogEntry[]', '调查手记，每条包含 time、kind、text'],
        ['endingId / endingReason', 'string', '结局 ID 与判定依据，空字符串表示尚未结案'],
        ['activeEventId', 'string', '进行中的事件 ID，用于进程恢复后重新弹出事件层'],
    ], widths_cm=[4.6, 2.0, 9.4], font_size=10)
    add_body(doc, '内容定义使用强类型接口。EventNodeDef 描述事件节点的标题、类型、说话人、段落、重复段落、选项、解锁条件（requiresFlags、requiresAnyFlag、requiresClue、requiresCluesAny）、锁定文案、repeatable、maxAlert、alertBlockedText、grantClueOnOpen、grantFlagsOnOpen 与 unlockScenesOnOpen。ChoiceDef 描述选项文本、outcome、clueId、setFlags、removeFlags、unlockScenes、alertDelta、nextEventId、completes 与选项前置条件。DeductionDef 描述标题、所需线索集合、前置推理链、成功文案与失败提示。EndingDef 描述结局 ID、标题、副标题、评级、颜色、正文与是否为真相结局。')

    add_h2(doc, '3.4 接口定义')
    add_body(doc, 'CaseEngine 对页面与测试暴露的主要接口如表 4 所示，返回值均为普通对象或对象数组，便于 ArkUI 绑定与单元测试断言。')
    add_table(doc, '表4 CaseEngine 主要接口', ['接口', '输入', '输出', '说明'], [
        ['newGame / fromState', '内容包、状态、可选时钟', 'CaseEngine', '新建对局或从存档状态恢复引擎'],
        ['getState / getProgress / getKeyStatus', '无', 'GameState / ProgressInfo / string[]', '状态快照、阶段进度与关键状态标签'],
        ['getSceneViews / getEventCards / getClueViews / getDeductionViews', '场景 ID（仅热点卡片）', '视图数组', '为界面提供只读视图数据'],
        ['switchScene', 'sceneId', 'ActionResult', '切换场景，校验存在性与解锁状态'],
        ['openEvent / closeActiveEvent / resumeActiveEvent', 'eventId 或无', 'ActionResult / void', '打开事件、关闭弹层、恢复进行中事件'],
        ['choose', 'eventId、choiceId', 'ActionResult', '校验选项并结算线索、标记、场景、警觉值与后续事件'],
        ['verifyDeduction', 'deductionId、clueIds[]', 'DeductionResult', '顺序、空选择、持有性与集合严格匹配校验'],
        ['canJudge / judge', '无 / FinalJudgment', 'boolean / JudgeResult', '终局前置检查与四条件结局判定'],
        ['getEnding / getEndingReason', '无', 'EndingDef 或 null / string', '读取结局定义与判定依据'],
    ], widths_cm=[5.2, 3.4, 3.5, 3.9], font_size=10)

    add_body(doc, '持久化接口如表 5 所示。SaveRepository 的 load 返回 LoadResult，其 status 取值为 empty、ok、corrupted，message 为界面可直接展示的中文说明；save 返回布尔值表示是否写入成功；clear 在失败时也不抛出异常。')
    add_table(doc, '表5 持久化服务主要接口', ['接口', '签名或输入', '说明'], [
        ['SaveStore', 'loadRaw / saveRaw / remove', '存储抽象接口；PreferencesSaveStore 与 MemorySaveStore 分别实现'],
        ['PreferencesSaveStore.open', 'context: common.UIAbilityContext', '打开 store 名为 mist_archive_store 的 Preferences 实例，存档键为 save_slot_main'],
        ['SaveCodec.serialize', 'state: GameState', '生成包含 schemaVersion、savedAt、checksum、payload 的信封 JSON 字符串'],
        ['SaveCodec.deserialize', 'raw: string, content?: GameContent', '校验失败抛出带 code 的 SaveDataError，code 包括 EMPTY、MALFORMED、VERSION、CHECKSUM、INVALID_STATE'],
        ['SaveRepository.load', 'content?: GameContent', '返回 LoadResult，不抛出异常'],
        ['SaveRepository.save / clear', 'state / 无', '写入或删除存档并 flush，失败时返回 false 或忽略'],
    ], widths_cm=[4.0, 5.0, 7.0], font_size=10)

    add_h2(doc, '3.5 与其他模块的交互关系')
    add_body(doc, '启动阶段，EntryAbility.onCreate 设置深色模式；onWindowStageCreate 调用 PreferencesSaveStore.open(this.context) 并把实例绑定到 SaveRepository 单例；若初始化抛错，则调用 bindMemory 降级并仍然加载 pages/Index，保证应用可以进入。页面加载后 Index.aboutToAppear 调用 bootstrap 读取存档：status 为 ok 时用 CaseEngine.fromState 恢复快照，若 activeEventId 非空则调用 resumeActiveEvent 直接弹出事件层；status 为 empty 或 corrupted 时在标题页给出提示，损坏存档不会被用于继续游戏。')
    add_body(doc, '交互阶段，视图组件只发出回调，Index 统一调用引擎并刷新数据。例如点击热点会依次执行 openEvent、refresh、persistNow；选择选项后执行 choose，若返回 gainedClueId 则查询线索视图并显示顶部浮层，随后刷新并保存；验证推理调用 verifyDeduction 并在推理页展示反馈横幅；提交终局调用 judge，成功后读取结局定义并切换到 EndingView，同时保存结局状态。测试模块直接实例化 CaseEngine、SaveCodec、SaveRepository 与 MemorySaveStore，不需要启动 UIAbility 或真机。')

    # ---------- 4 关键代码实现 ----------
    add_h1(doc, '4 关键代码实现')
    add_body(doc, '本章展示本人负责模块的核心代码、实现思路与对应 Git 提交。代码节选与仓库文件一致，行号不在此列出。')

    add_h2(doc, '4.1 事件解锁与打开：' + C_ENGINE)
    add_body(doc, '事件解锁判断集中在 isEventUnlocked。它依次检查场景是否解锁、requiresFlags 是否全部满足、requiresAnyFlag 是否任一满足、requiresClue 是否持有以及 requiresCluesAny 是否任一持有，从而把多种条件组合统一在一个入口中。openEvent 在此基础上增加结案检查、参数合法性、maxAlert 毁证分支、重复访问与首次自动效果。maxAlert 分支只返回 blocked 视图并记录 blockedEvents，不授予线索，从数据层保证“打草惊蛇”不可逆。')
    add_code(doc, '''isEventUnlocked(def: EventNodeDef): boolean {
  if (!this.state.unlockedScenes.includes(def.sceneId)) {
    return false;
  }
  if (def.requiresFlags !== undefined && def.requiresFlags.length > 0) {
    for (const flag of def.requiresFlags) {
      if (!this.hasFlag(flag)) { return false; }
    }
  }
  if (def.requiresAnyFlag !== undefined && def.requiresAnyFlag.length > 0) {
    let any: boolean = false;
    for (const flag of def.requiresAnyFlag) {
      if (this.hasFlag(flag)) { any = true; break; }
    }
    if (!any) { return false; }
  }
  if (def.requiresClue !== undefined && !this.hasClue(def.requiresClue)) {
    return false;
  }
  if (def.requiresCluesAny !== undefined && def.requiresCluesAny.length > 0) {
    let any: boolean = false;
    for (const clueId of def.requiresCluesAny) {
      if (this.hasClue(clueId)) { any = true; break; }
    }
    if (!any) { return false; }
  }
  return true;
}''', '代码1 事件解锁条件判断（CaseEngine.ets）')
    add_body(doc, 'openEvent 中毁证分支如下。警觉值大于事件允许的 maxAlert 时，返回 blocked 事件视图并写入 blockedEvents 与警告日志，之后即使玩家强行调用 choose 也会被 LOCKED 拦截。')
    add_code(doc, '''// 打草惊蛇值过高：证据被抢先破坏
if (def.maxAlert !== undefined && this.state.alertLevel > def.maxAlert) {
  const blockedView: EventView = new EventView();
  blockedView.eventId = def.id;
  blockedView.sceneId = def.sceneId;
  blockedView.title = def.hotspotTitle;
  blockedView.type = def.type;
  blockedView.blocked = true;
  blockedView.blockedText = def.alertBlockedText !== undefined
    ? def.alertBlockedText : '这里已经被人抢先破坏。';
  blockedView.paragraphs = [blockedView.blockedText];
  result.ok = true;
  result.code = ActionError.OK;
  result.eventView = blockedView;
  result.message = '现场已被破坏';
  if (!this.state.visitedEvents.includes(def.id) &&
      !this.state.blockedEvents.includes(def.id)) {
    this.state.blockedEvents.push(def.id);
    this.pushLog('warn', '你慢了一步：' + blockedView.blockedText);
    this.touch();
  }
  return result;
}''', '代码2 打草惊蛇导致现场被毁的分支（CaseEngine.ets）')

    add_h2(doc, '4.2 选项结算：' + C_ENGINE)
    add_body(doc, 'choose 是状态变化最集中的方法。它先进行结案、事件存在性、重复调查、毁证、选项存在性与选项条件校验，全部通过后按固定顺序结算：线索、标记增删、场景解锁、警觉值变化、结果与日志、访问标记与后续事件。将警觉值夹在 0 到 3 之间，避免越界；completes 为 false 的选项不标记已调查，使玩家可以稍后回来继续，例如“先记下位置”。')
    add_code(doc, '''// 1. 线索
if (choice.clueId !== undefined) {
  const gained: boolean = this.addClue(choice.clueId);
  if (gained) { result.gainedClueId = choice.clueId; }
}
// 2. 标记
if (choice.setFlags !== undefined) {
  for (const flag of choice.setFlags) { this.addFlag(flag); }
}
if (choice.removeFlags !== undefined) {
  for (const flag of choice.removeFlags) { this.removeFlag(flag); }
}
// 3. 场景解锁
if (choice.unlockScenes !== undefined) {
  for (const sceneId of choice.unlockScenes) {
    if (this.unlockScene(sceneId)) {
      const scene: SceneDef | undefined = this.findScene(sceneId);
      if (scene !== undefined) {
        result.unlockedSceneId = sceneId;
        result.message = '新场景解锁：' + scene.name;
      }
    }
  }
}
// 4. 打草惊蛇值
if (choice.alertDelta !== undefined && choice.alertDelta !== 0) {
  const before: number = this.state.alertLevel;
  const after: number = Math.max(0, Math.min(MAX_ALERT, before + choice.alertDelta));
  this.state.alertLevel = after;
  if (after > before) {
    this.pushLog('warn', '你的举动让沈砚起了警觉（打草惊蛇 +' +
      (after - before) + '，当前 ' + after + '/' + MAX_ALERT + '）');
  }
}
// 5. 记录结果与访问状态
result.ok = true;
result.outcome = choice.outcome;
result.message = result.message === '' ? '行动完成' : result.message;
result.nextEventId = choice.nextEventId !== undefined ? choice.nextEventId : '';
this.pushLog('action', '「' + def.hotspotTitle + '」' + choice.outcome);
if (choice.completes !== false) {
  this.markVisited(def.id);
  this.state.activeEventId = result.nextEventId !== '' ? result.nextEventId : '';
} else {
  this.state.activeEventId = '';
}
this.touch();''', '代码3 选项效果按固定顺序结算（CaseEngine.ets）')

    add_h2(doc, '4.3 推理链验证：' + C_ENGINE)
    add_body(doc, 'verifyDeduction 实现了五项规则：推理链存在、未重复通过、前置推理链已完成、至少选择一条线索、所选线索均已持有。只有通过前五项检查才计入一次有效尝试，避免空点击或未持有线索拉高尝试次数。随后对线索去重并做严格集合比较，失败时区分“既有缺口又混入无关”“只混入无关”“不足以解释全部疑点”三种反馈，并把推理链记入 failedDeductionIds；通过后从失败列表移除并写入 verified_ 前缀标记。')
    add_code(doc, '''for (const pre of def.requiresDeductions) {
  if (!this.state.deductions.includes(pre)) {
    const preDef: DeductionDef | undefined = this.findDeduction(pre);
    result.code = ActionError.DEDUCTION_ORDER;
    result.message = '请先完成前一条推理链：' +
      (preDef !== undefined ? preDef.title : pre);
    return result;
  }
}
if (clueIds.length === 0) {
  result.code = ActionError.EMPTY_SELECTION;
  result.message = '请至少选择一条线索作为推理依据。';
  return result;
}
const selected: string[] = [];
for (const id of clueIds) {
  if (!selected.includes(id)) { selected.push(id); }
}
for (const id of selected) {
  if (!this.hasClue(id)) {
    result.code = ActionError.CLUE_NOT_HELD;
    result.message = '你还没有获得所选线索，无法用它作为推理依据。';
    return result;
  }
}
// 走到这里才算一次有效提交
this.state.deductionAttempts++;
const matched: boolean = selected.length === def.requiredClues.length &&
  def.requiredClues.every((id: string) => selected.includes(id));
if (matched) {
  this.state.deductions.push(def.id);
  const failIndex: number = this.state.failedDeductionIds.indexOf(def.id);
  if (failIndex >= 0) { this.state.failedDeductionIds.splice(failIndex, 1); }
  this.pushLog('deduce', '推理验证通过：「' + def.title + '」');
  this.touch();
  result.ok = true;
  result.code = ActionError.OK;
  result.passed = true;
  result.message = def.successText;
  result.gainedFlag = 'verified_' + def.id;
  return result;
}
this.state.deductionFailures++;
if (!this.state.failedDeductionIds.includes(def.id)) {
  this.state.failedDeductionIds.push(def.id);
}''', '代码4 推理链的前置、选择校验与集合匹配（CaseEngine.ets）')

    add_h2(doc, '4.4 多结局判定：' + C_ENGINE)
    add_body(doc, 'judge 在确认线索数量达到下限、嫌疑人与动机合法、物证不超过两份且均已持有后，计算四个布尔条件。四个条件全部为真进入 ending_truth，否则进入 ending_mist。遗憾结局的 endingReason 按“指认对象错、性质错、推理链未闭合、物证不足”的优先级生成，其中推理链未闭合还会检查 blockedEvents 是否包含 bell_tape，从而区分“打草惊蛇毁证”和“普通仓促结案”。')
    add_code(doc, '''const suspectOk: boolean = judgment.suspectId === TRUTH_CONDITIONS.suspectId;
const motiveOk: boolean = judgment.motiveId === TRUTH_CONDITIONS.motiveId;
const evidenceOk: boolean = TRUTH_CONDITIONS.requiredEvidence.every(
  (id: string) => evidence.includes(id));
const deductionsOk: boolean = TRUTH_CONDITIONS.requiredDeductions.every(
  (id: string) => this.state.deductions.includes(id));

if (suspectOk && motiveOk && evidenceOk && deductionsOk) {
  result.endingId = 'ending_truth';
  result.endingReason = '证据链完整：伪造现场、目击者证词与私自送修的动机全部得到验证。';
} else {
  result.endingId = 'ending_mist';
  if (!suspectOk) {
    result.endingReason = '你指认的对象并不是真正转移善本的人。';
  } else if (!motiveOk) {
    result.endingReason = '你找对了人，却误判了这件事的性质。';
  } else if (!deductionsOk) {
    const blockedTape: boolean = this.state.blockedEvents.includes('bell_tape');
    result.endingReason = blockedTape
      ? '你打草惊蛇，关键磁带被毁，推理链没能闭合便仓促结案。'
      : '你的方向没错，但推理链尚未闭合就仓促得出了结论。';
  } else {
    result.endingReason = '你的判断方向没错，但提交的关键物证还不足以支撑结论。';
  }
}
this.state.endingId = result.endingId;
this.state.endingReason = result.endingReason;
this.state.activeEventId = '';''', '代码5 终局四条件判定与遗憾结局原因分支（CaseEngine.ets）')

    add_h2(doc, '4.5 存档编解码与校验：' + C_PERSIST)
    add_body(doc, 'SaveCodec 用 FNV-1a 32 位哈希计算 payload 的校验和，哈希乘法用移位加法实现并强制无符号右移，避免 JavaScript 32 位有符号整数溢出导致的不一致。serialize 生成信封 JSON；deserialize 对空字符串、非法 JSON、信封字段缺失、版本不符、校验和不符分别抛出不同 code 的 SaveDataError，再调用 normalize 与 validateAgainstContent 完成结构和内容校验。normalize 显式逐字段重建 GameState，不使用对象展开或原型赋值，因此不会把未知字段带入运行态，也能为旧存档补齐 failedDeductionIds、blockedEvents 等新增字段。')
    add_code(doc, '''static fnv1a(text: string): string {
  let hash: number = 0x811c9dc5;
  for (let i = 0; i < text.length; i++) {
    hash = hash ^ text.charCodeAt(i);
    hash = (hash + ((hash << 1) + (hash << 4) + (hash << 7) +
      (hash << 8) + (hash << 24))) >>> 0;
  }
  return ('00000000' + hash.toString(16)).slice(-8);
}

static serialize(state: GameState): string {
  const payload: string = JSON.stringify(state);
  const envelope: SaveEnvelope = {
    schemaVersion: SAVE_SCHEMA_VERSION,
    savedAt: state.updatedAt,
    checksum: SaveCodec.fnv1a(payload),
    payload: payload
  };
  return JSON.stringify(envelope);
}

static deserialize(raw: string, content?: GameContent): GameState {
  if (raw.trim().length === 0) {
    throw new SaveDataError('EMPTY', '存档内容为空');
  }
  let envelope: SaveEnvelope;
  try {
    envelope = JSON.parse(raw) as SaveEnvelope;
  } catch (err) {
    throw new SaveDataError('MALFORMED', '存档格式损坏，无法解析');
  }
  if (envelope === null || typeof envelope !== 'object' ||
      typeof envelope.payload !== 'string' ||
      typeof envelope.checksum !== 'string' ||
      typeof envelope.schemaVersion !== 'number') {
    throw new SaveDataError('MALFORMED', '存档信封字段缺失');
  }
  if (envelope.schemaVersion !== SAVE_SCHEMA_VERSION) {
    throw new SaveDataError('VERSION', '存档版本不兼容：' + envelope.schemaVersion);
  }
  const actual: string = SaveCodec.fnv1a(envelope.payload);
  if (actual !== envelope.checksum) {
    throw new SaveDataError('CHECKSUM', '存档校验失败，数据可能被篡改或损坏');
  }
  let parsed: GameState;
  try {
    parsed = JSON.parse(envelope.payload) as GameState;
  } catch (err) {
    throw new SaveDataError('MALFORMED', '存档负载无法解析');
  }
  const state: GameState = SaveCodec.normalize(parsed);
  if (content !== undefined) {
    SaveCodec.validateAgainstContent(state, content);
  }
  return state;
}''', '代码6 存档信封、FNV-1a 校验与反序列化流程（SaveCodec.ets）')

    add_h2(doc, '4.6 Preferences 持久化与容错降级：' + C_PERSIST)
    add_body(doc, 'PreferencesSaveStore 封装 @kit.ArkData 的 preferences：打开名为 mist_archive_store 的存储实例，以 save_slot_main 为键读写完整信封字符串，并在 put 与 delete 后立即 flush，保证写入落到持久化文件。SaveRepository 的 load 捕获读取与解码异常并转换为 corrupted 状态，save 捕获写入异常返回 false。EntryAbility 在加载页面前初始化仓库，初始化失败时绑定 MemorySaveStore，使应用仍然可以进入并游玩，只是本次会话不落盘。')
    add_code(doc, '''// PreferencesSaveStore.ets
const STORE_NAME: string = 'mist_archive_store';
const SAVE_KEY: string = 'save_slot_main';

async loadRaw(): Promise<string> {
  const value = await this.pref.get(SAVE_KEY, '');
  if (typeof value === 'string') { return value as string; }
  return '';
}

async saveRaw(value: string): Promise<void> {
  await this.pref.put(SAVE_KEY, value);
  await this.pref.flush();
}

static async open(context: common.UIAbilityContext): Promise<PreferencesSaveStore> {
  const pref: preferences.Preferences =
    await preferences.getPreferences(context, STORE_NAME);
  return new PreferencesSaveStore(pref);
}

// EntryAbility.ets：先绑定仓库再加载页面，失败降级为内存存档
this.initRepository().then(() => {
  windowStage.loadContent('pages/Index', (err) => {
    if (err.code) {
      hilog.error(DOMAIN, TAG, 'Failed to load the content. Cause: %{public}s',
        JSON.stringify(err));
      return;
    }
    hilog.info(DOMAIN, TAG, 'Succeeded in loading the content.');
  });
}).catch((err: Error) => {
  hilog.error(DOMAIN, TAG, 'Init repository failed: %{public}s', err.message);
  SaveRepository.getInstance().bindMemory();
  windowStage.loadContent('pages/Index');
});''', '代码7 Preferences 存储实现与启动阶段绑定（PreferencesSaveStore.ets、EntryAbility.ets）')

    add_h2(doc, '4.7 ArkUI 状态编排、联动与动效：' + C_UI + '、' + C_APP)
    add_body(doc, 'Index 使用 @State 管理屏幕、页签、进度、视图数组、事件弹层、线索浮层、反馈横幅和结局数据。bootstrap 读取存档后调用 applyEngine 恢复界面；每个交互方法在引擎调用成功后执行 refresh 与 persistNow，把最新快照通过 SaveRepository.save 写入 Preferences。以下代码节选展示了线索板通过 @Observed 与 @ObjectLink 共享焦点，以及事件弹层与总控页的过渡动画。')
    add_code(doc, '''// ClueBoardView.ets：卡片与详情共享同一焦点对象
@Observed
class ClueFocus {
  selectedId: string = '';
}

struct ClueCard {
  @ObjectLink focus: ClueFocus;
  @Prop clue: ClueView = new ClueView();
  // 点击时 focus.selectedId = clue.id，两张卡片与详情面板自动刷新
}

struct ClueDetailCard {
  @ObjectLink focus: ClueFocus;
  @Prop clues: ClueView[] = [];
}

// EventSheet.ets：底部弹层滑入过渡
.transition(TransitionEffect.move(TransitionEdge.BOTTOM)
  .animation({ duration: 280, curve: Curve.EaseOut }))

// Index.ets：结果横幅与线索浮层的进出场
.transition(TransitionEffect.move(TransitionEdge.TOP).combine(TransitionEffect.OPACITY)
  .animation({ duration: 260, curve: Curve.EaseOut }))

// Index.ets：自动存档（每次成功操作后调用）
private persistNow(): void {
  SaveRepository.getInstance().save(this.engine.getState()).then((ok: boolean) => {
    if (ok) {
      this.savedAt = this.engine.getState().updatedAt;
      this.saveFlash = '已自动存档';
    }
  });
}''', '代码8 ArkUI 状态联动与动效、自动存档节选（ClueBoardView.ets、EventSheet.ets、Index.ets）')

    add_h2(doc, '4.8 Git Commit 记录')
    add_body(doc, '仓库提交历史如下，报告引用的提交均为本地真实提交。若后续按要求修改作者信息或压缩提交，hash 会变化，可运行 tools/build_report.py 重新生成本报告以同步引用。')
    add_table(doc, '表6 Git 提交记录与对应内容', ['提交 hash', '提交说明', '主要内容与报告对应章节'], [
        [C_INIT, 'chore: 初始化鸿蒙工程骨架与模块资源', '工程配置、AppScope、资源、备份 Ability（第 2 章）'],
        [C_MODEL, 'feat(model,data): 建立推理业务数据模型与《迷雾档案》剧情内容', 'ContentModels、GameState、GameViews、GameContent（3.3 节）'],
        [C_ENGINE, 'feat(engine): 实现线索推理引擎与多结局判定规则', 'CaseEngine 全部规则（4.1 至 4.4 节）'],
        [C_PERSIST, 'feat(persistence): 实现存档编解码校验与 Preferences 持久化', 'SaveCodec、SaveStore、PreferencesSaveStore、SaveRepository、EntryAbility（4.5、4.6 节）'],
        [C_UI, 'feat(ui): 实现调查、线索板、推理验证、终局判断与结局视图', 'common、components、views（4.7 节）'],
        [C_APP, 'feat(app): 组装主入口状态编排、自动存档与动画反馈', 'pages/Index.ets（4.7 节）'],
        [C_TEST, 'test: 新增 29 条自动化测试与本地校验脚本', 'entry/src/test 下 4 个测试文件、tools/run-tests.js、tools/test-results.txt（第 5 章）'],
    ], widths_cm=[2.3, 6.3, 7.4], font_size=10)

    # ---------- 5 模块测试 ----------
    add_h1(doc, '5 模块测试')
    add_h2(doc, '5.1 测试策略与环境')
    add_body(doc, '本人负责模块的自动化测试使用 Hypium 风格编写，共 29 条，分布在 entry/src/test 下四个文件：MistContent.test.ets 3 条、MistEngine.test.ets 15 条、MistPersistence.test.ets 10 条、LocalUnit.test.ets 1 条。测试覆盖正常流程、边界条件和异常情况三类，断言直接检查返回码、状态字段、数组内容和中文提示关键字。')
    add_body(doc, '由于开发机没有可用的模拟器镜像或连接的真机，DevEco Studio 的本地测试任务也未在命令行暴露，本人编写了 tools/run-tests.js：它使用 DevEco Studio 自带 TypeScript 编译器把 model、data、engine、service（排除依赖 @kit.ArkData 的 PreferencesSaveStore.ets）以及 entry/src/test 下的同一份用例源码转译到临时目录，再通过一个轻量 Hypium 兼容层在 Node 18 中执行，支持异步 done 回调与超时。该方式验证的是纯逻辑层；PreferencesSaveStore 与 ArkUI 渲染需要在真机或模拟器中复核，这一点已在 README 与需求说明书中如实标注。')
    add_code(doc, '''总计：29 条    通过：29    失败：0    耗时：20ms''', '代码9 tools/test-results.txt 实际运行结果摘要')

    add_h2(doc, '5.2 典型测试用例与运行结果')
    add_body(doc, '表 7 从三类测试中选取 12 条代表性用例，给出 Mock 输入、预期结果、实际运行结果与测试说明。全部 29 条用例的清单见附录 A，实际运行结果均为通过。')
    test_rows = [
        ['正常', '引擎_Case01 完整真相路线进入结局一', '新建引擎，按序完成序厅与地下搜证、获得磁带，验证三条推理链，提交沈砚、私自送修、物证 clue_box 与 clue_tape', 'endingId 为 ending_truth，判定依据包含证据链完整', '通过', '覆盖主线玩法与四条件同时满足'],
        ['正常', '存储_Case01 存档往返一致', 'sampleState：持有 clue_box、clue_sign，3 个场景解锁，3 个事件已访问', '反序列化后线索、标记、场景、事件、时间戳与 JSON 序列化结果均与原状态一致', '通过', '验证 serialize/deserialize 无损'],
        ['正常', '存储_Case02 仓库写入后恢复并继续调查', '绑定 MemorySaveStore，save 后 load，再用恢复状态创建引擎并打开 hall_box', 'save 返回 true，load 为 ok，线索数为 2，恢复后可打开 hall_box', '通过', '模拟杀进程后恢复并可继续操作'],
        ['边界', '引擎_Case05 三条推理链必须按顺序验证', '先拿 clue_sign 与 clue_key，跳过 ded_fake 直接验证 ded_witness；随后验证 ded_fake 再验证 ded_witness', '第一次返回 DEDUCTION_ORDER 且尝试次数为 0；完成 ded_fake 后 ded_witness 解锁但仍因缺磁带失败', '通过', '验证前置顺序与尝试次数边界'],
        ['边界', '引擎_Case06 线索不足三条时禁止终局判断', '接受委托并取得 clue_box、clue_sign 共 2 条线索后调用 judge；再取得第 3 条线索', 'canJudge 为 false，judge 返回 JUDGE_NOT_READY 且 endingId 为空；第 3 条线索后 canJudge 为 true', '通过', '覆盖 3 条线索门槛的下界与上界'],
        ['边界', '引擎_Case14 打草惊蛇导致磁带被毁', '质疑林晚 lin_accuse 与试探沈砚 shen_probe 使警觉值达到 2，推进至钟楼打开 bell_tape 并尝试选择 tape_keep', '警觉值为 2，事件视图 blocked 为 true 且提示被毁，choose 返回 LOCKED，clue_tape 不可得，终局进入 ending_mist', '通过', '验证 maxAlert 规则与不可逆影响'],
        ['边界', '存储_Case10 旧存档缺少新增字段时自动补默认值', '手工构造缺少 failedDeductionIds 与 blockedEvents 的旧 payload 并封装信封', 'deserialize 成功，两字段被补为空数组，其余字段保持', '通过', '验证向前兼容策略'],
        ['异常', '引擎_Case07 非法事件与非法选项不改变状态', '打开 not_exist_event、选择 not_exist_choice、切换到 moon_base', '分别返回 INVALID_EVENT、INVALID_CHOICE、INVALID_SCENE，线索/标记/访问事件/当前场景数量不变', '通过', '验证无效操作幂等且不污染状态'],
        ['异常', '引擎_Case08 未满足条件的事件与未解锁场景被拦截', '未接受委托时切换 basement 与 belltower；接受后进入 basement 提前打开 base_keycabinet 与 base_archive，并强行选择未解锁选项 zhou_threaten', '未解锁场景返回 SCENE_LOCKED；条件不足事件返回 LOCKED 并带锁定提示；隐藏选项返回 INVALID_CHOICE', '通过', '覆盖事件、场景、选项三层权限拦截'],
        ['异常', '存储_Case05 篡改载荷触发校验失败', '把序列化信封 payload 中的 clue_sign 替换为 clue_tape，保留旧 checksum 后反序列化', '抛出 SaveDataError，code 为 CHECKSUM', '通过', '验证完整性校验可发现篡改'],
        ['异常', '存储_Case06 存档版本不兼容被拒绝', '将信封 schemaVersion 改为 99 后反序列化', '抛出 SaveDataError，code 为 VERSION', '通过', '验证版本隔离'],
        ['异常', '存储_Case08 仓库读到损坏存档返回 corrupted 且不抛出', 'MemorySaveStore 注入 checksum 为 deadbeef、payload 为 {} 的原始串，调用 repository.load', 'load 不抛异常，status 为 corrupted，state 为 null，message 非空', '通过', '验证界面层兜底契约'],
    ]
    add_table(doc, '表7 代表性测试用例：Mock 输入、预期结果与实际运行结果', ['类别', '用例', 'Mock 输入', '预期与实际结果', '实际', '测试说明'], test_rows, widths_cm=[1.2, 3.2, 4.2, 4.0, 1.0, 2.4], font_size=9)

    add_h2(doc, '5.3 实际运行输出与测试说明')
    add_body(doc, '在仓库根目录执行 DevEco Studio 自带 Node 运行 tools/run-tests.js，输出逐条以“通过”标记列出 29 条用例，末尾统计为“总计：29 条 通过：29 失败：0 耗时：20ms”，完整原始输出保存在 tools/test-results.txt 并随测试提交入库。首次运行时曾出现 4 条用例失败，复查后确认均是用例自身预期写错：Case05 低估了无磁带时 ded_witness 的返回码、Case08 未接受委托时打开地下事件返回的是 SCENE_LOCKED 而非 LOCKED、Case12 构造线索数时少算了一条、Case14 达到警觉值 2 需要用两个加警觉选项。修正用例或断言后全部通过，生产代码未因这些失败而放宽规则。')
    add_body(doc, '测试的局限在于：Node 校验器只执行纯逻辑层，不执行 ArkUI 渲染与真实 Preferences 读写；PreferencesSaveStore 仅在 EntryAbility 启动流程中通过类型检查与编译，其真实读写行为需要真机或模拟器验证。测试用例数量满足课程“至少 6 条、覆盖正常/边界/异常”的要求，独立完成者也满足“每位成员至少 3 条”的要求。')

    # ---------- 6 运行结果与总结 ----------
    add_h1(doc, '6 运行结果与总结')
    add_h2(doc, '6.1 构建与实际运行结果')
    add_body(doc, '工程在 DevEco Studio 5.0.13.230 与 HarmonyOS SDK 5.0.5(17) 下通过 hvigor 执行 assembleHap 构建，输出 BUILD SUCCESSFUL，生成未签名安装包 entry/build/default/outputs/default/entry-default-unsigned.hap（约 75 万字节）。构建过程验证了 ArkTS 类型检查、资源引用、页面注册、模块依赖与打包流程均可用。')
    add_body(doc, '本机没有可用的模拟器镜像（Emulator 目录只有版本信息文件），hdc list targets 也没有连接设备，且工程未配置签名，因此尚未完成真机安装与界面实际运行截图、录屏。README 第六节已列出待补拍截图和录屏清单与具体步骤，包括标题页、调查现场、事件弹层、线索板、推理页、终局页、两个结局以及杀进程恢复界面；提交前应在模拟器或真机运行后补拍并提交到 docs/screenshots 目录。')
    add_body(doc, '本人完成的内容包括：需求分析与软件需求说明书；领域模型、剧情内容与推理引擎；存档编解码、校验、Preferences 实现与仓库容错；六个业务视图、两个浮层组件与主题；Index 总控状态编排、自动存档与动效；29 条自动化测试与 Node 校验脚本；架构图、玩法流程图、README 与本报告。')

    add_h2(doc, '6.2 持久化恢复验证')
    add_body(doc, '持久化恢复在测试层通过三类证据验证：其一，存储 Case01 证明序列化与反序列化往返后状态完全一致；其二，存储 Case02 使用 MemorySaveStore 模拟写入与重新读取，恢复后的引擎能继续打开事件并推进；其三，引擎 Case15 在事件弹层打开时只保留序列化字符串，重建引擎后 resumeActiveEvent 能恢复同一事件及可选项并继续完成选择，主动关闭弹层后 activeEventId 被清空且 resumeActiveEvent 返回失败。此外，存储 Case08 证明损坏存档会被仓库转换为 corrupted 而不崩溃，存储 Case10 证明旧存档缺字段会自动补默认值。真机上的 Preferences 落盘与杀进程恢复需按 README 步骤补测。')

    add_h2(doc, '6.3 对鸿蒙技术用途与局限的认识')
    add_body(doc, '本项目使用的主要鸿蒙技术是 ArkData 的 Preferences 与 ArkUI 的声明式状态管理。以 Preferences 为例，它适合保存少量、结构简单的键值型配置或单槽位进度：接口简单，getPreferences 后通过 get/put/delete 操作并 flush 落盘，不需要建库建表，很适合本应用把整个 GameState 序列化成单个字符串保存。实际开发中我发现两个需要注意的点：第一，put 之后必须调用 flush，否则数据可能只停留在内存缓存，进程被杀会丢失；第二，Preferences 不适合大量数据、复杂查询、多表关联或需要事务的场景，单个 value 也有长度限制，如果后续要增加多存档槽位、历史回放或线索统计，继续把 JSON 塞进一个键会带来读写放大和迁移困难，此时应改用关系型数据库 RDB，并按版本管理表结构。')
    add_body(doc, '另一个体会是 Preferences 的平台调用无法在普通 Node 环境中执行，因此我把存储抽象为 SaveStore 接口：真实实现依赖 @kit.ArkData，测试与降级使用内存实现，业务层与界面层只依赖接口和 SaveRepository。这样既能在没有设备的环境验证编解码和恢复逻辑，也在初始化失败时保证应用仍可进入。局限在于内存存档不持久，必须在 README 和报告中明确说明，不能把 Node 测试结果当成真机验证。')

    add_h2(doc, '6.4 核查技术资料的方法')
    add_body(doc, '开发过程中我主要用三种方式核查资料。第一，直接查看本机 HarmonyOS SDK 的 TypeScript 类型声明与模板工程，例如在 SDK 的 ets/api 与 kits 目录下核对 @kit.ArkData、@kit.AbilityKit、@kit.ArkUI 的导出名称、方法签名与异步返回类型，并以 DevEco Studio 自带模板工程为参照确认 Stage 模型的 module.json5、build-profile.json5 与 hvigor 配置格式。第二，查阅华为开发者联盟官方文档中关于 ArkUI 状态管理、Preferences 数据持久化、Hypium 测试和 DevEco Studio 预览器的说明，并与 hvigor 编译日志、ArkTS 编译报错逐条对照；例如泛型数组 find、匿名对象字面量类型标注等问题都是通过编译器错误信息定位后修正的。第三，用最小化实验验证假设，例如为确认本机是否能运行 Previewer 和本地测试，我实际执行了 hvigor 任务列表、PreviewBuild、Previewer 命令和 Node 转译脚本，根据真实输出决定采用 Node 校验器并在文档中标注限制，而不是凭印象声称已完成真机测试。')

    add_h2(doc, '6.5 未来需要继续学习的问题与资料路径')
    add_body(doc, '第一，需要学习在 DevEco Studio 中正确配置模拟器、签名与 Hypium 本地测试，补齐真机截图、录屏与 Preferences 平台调用验证；资料路径为华为开发者联盟官方文档的 DevEco Studio 使用指南与 HarmonyOS 测试指南，以及本机 DevEco Studio 安装目录下的插件与模板。第二，需要学习 RDB 关系型数据库的表结构设计、事务、版本迁移与查询优化，为多存档槽位和统计功能做准备；资料路径为官方文档数据持久化章节和 SDK 中 @kit.ArkData 的 relationalStore 类型声明。第三，需要进一步学习 ArkUI 的高级状态管理与性能优化，例如状态装饰器适用范围、组件复用、长列表与复杂动效；资料路径为官方 ArkUI 开发指南、SDK 示例和 DevEco Studio 预览器调测功能。第四，需要学习应用签名、权限声明、上架流程与隐私合规，为真实发布做准备；资料路径为 AppGallery Connect 文档与应用发布指南。')

    # 参考文献
    add_h1(doc, '参考文献')
    refs = [
        '[1] 华为技术有限公司. HarmonyOS 开发者文档[EB/OL]. [2026-12-17]. https://developer.huawei.com/consumer/cn/doc/.',
        '[2] 华为技术有限公司. UI 预览（DevEco Studio）[EB/OL]. [2026-12-17]. https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/ui-ide-previewer.',
        '[3] 华为技术有限公司. HarmonyOS SDK 5.0.5(17) 本地类型声明与 API 定义[Z]. 本机路径：C:\\Program Files\\Huawei\\DevEco Studio\\sdk\\default.',
        '[4] 华为技术有限公司. DevEco Studio 5.0.13.230 内置工程模板、hvigor 构建工具与 Hypium 测试框架[Z]. 本机路径：C:\\Program Files\\Huawei\\DevEco Studio.',
    ]
    for ref in refs:
        p = doc.add_paragraph()
        pf = p.paragraph_format
        pf.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
        pf.line_spacing_rule = WD_LINE_SPACING.SINGLE
        pf.space_before = Pt(0)
        pf.space_after = Pt(3)
        pf.left_indent = Pt(21)
        pf.first_line_indent = Pt(-21)
        r = p.add_run(ref)
        set_run_font(r, size=10.5)

    # 附录 A
    add_h1(doc, '附录A 完整测试用例清单')
    add_body(doc, '下表列出 entry/src/test 下全部 29 条自动化测试用例及其所属分类，实际运行结果均为通过。')
    appendix_rows = [
        ['LocalUnit.test.ets', 'assertContain', '异常/冒烟', '基础断言可用'],
        ['MistContent.test.ets', '内容_Case01_规模满足三场景十二节点六线索两结局', '正常', '内容规模下限与上限'],
        ['MistContent.test.ets', '内容_Case02_场景事件线索引用全部有效', '边界', '全部内容引用完整性'],
        ['MistContent.test.ets', '内容_Case03_两个结局由不同条件触发', '正常', '双结局条件差异'],
        ['MistEngine.test.ets', '引擎_Case01_完整真相路线进入结局一', '正常', '主线真相结局'],
        ['MistEngine.test.ets', '引擎_Case02_指认错误对象进入结局二', '正常', '遗憾结局分支：对象错'],
        ['MistEngine.test.ets', '引擎_Case03_找对人与性质但物证不足进入结局二', '边界', '遗憾结局分支：物证不足'],
        ['MistEngine.test.ets', '引擎_Case04_方向正确但推理链未闭合进入结局二', '边界', '遗憾结局分支：推理链未闭合'],
        ['MistEngine.test.ets', '引擎_Case05_三条推理链必须按顺序验证', '边界', '前置顺序与尝试次数'],
        ['MistEngine.test.ets', '引擎_Case06_线索不足三条时禁止终局判断', '边界', '终局线索门槛'],
        ['MistEngine.test.ets', '引擎_Case07_非法事件与非法选项不改变状态', '异常', '非法 ID 幂等'],
        ['MistEngine.test.ets', '引擎_Case08_未满足条件的事件与未解锁场景被拦截', '异常', '场景/事件/选项权限'],
        ['MistEngine.test.ets', '引擎_Case09_空选择与未持有线索不计入推理尝试', '异常/边界', '推理前置校验'],
        ['MistEngine.test.ets', '引擎_Case10_错误推理组合失败并记录次数与失败列表', '正常/边界', '推理失败原因与恢复'],
        ['MistEngine.test.ets', '引擎_Case11_已调查事件不可重复选择且不重复计数', '边界', '重复调查与未完成选项'],
        ['MistEngine.test.ets', '引擎_Case12_终局判断参数非法被拒绝', '异常', '终局参数校验'],
        ['MistEngine.test.ets', '引擎_Case13_周启敌对后可通过林晚调解重新获得磁带', '正常/边界', '人物关系与补救路径'],
        ['MistEngine.test.ets', '引擎_Case14_打草惊蛇导致磁带被毁只能进入结局二', '边界', '警觉值毁证规则'],
        ['MistEngine.test.ets', '引擎_Case15_中途退出后可恢复进行中的事件并继续', '正常/边界', '进行中事件恢复'],
        ['MistPersistence.test.ets', '存储_Case01_存档序列化与反序列化往返一致', '正常', '编解码无损'],
        ['MistPersistence.test.ets', '存储_Case02_写入仓库后可恢复完整进度', '正常', '仓库恢复并继续调查'],
        ['MistPersistence.test.ets', '存储_Case03_空仓库读取返回empty', '边界', '空存档状态'],
        ['MistPersistence.test.ets', '存储_Case04_空字符串与损坏JSON抛出对应错误', '异常', 'EMPTY 与 MALFORMED'],
        ['MistPersistence.test.ets', '存储_Case05_篡改载荷触发校验失败', '异常', 'CHECKSUM 校验'],
        ['MistPersistence.test.ets', '存储_Case06_存档版本不兼容被拒绝', '异常', 'VERSION 校验'],
        ['MistPersistence.test.ets', '存储_Case07_未知线索ID触发内容校验失败', '异常', 'INVALID_STATE 内容校验'],
        ['MistPersistence.test.ets', '存储_Case08_仓库读到损坏存档返回corrupted且不抛出', '异常', '仓库异常兜底'],
        ['MistPersistence.test.ets', '存储_Case09_清档后仓库恢复为空', '边界', 'clear 流程'],
        ['MistPersistence.test.ets', '存储_Case10_旧存档缺少新增字段时自动补默认值', '边界', '旧存档兼容'],
    ]
    add_table(doc, '表A.1 自动化测试用例完整清单', ['测试文件', '用例名称', '类别', '覆盖点'], appendix_rows, widths_cm=[3.4, 7.2, 1.8, 3.6], font_size=9)

    # 附录 B
    add_h1(doc, '附录B 工程交付件与复现命令')
    add_body(doc, '仓库根目录为 mist-archive，主要交付件包括：entry/src/main/ets 下的应用源码、entry/src/test 下的测试源码、docs/软件需求说明书.md、docs/diagrams 下的架构图与玩法流程图、README.md 以及本报告。以下命令均在仓库根目录的 PowerShell 中执行。')
    add_code(doc, '''# 运行 29 条自动化用例（使用 DevEco Studio 自带 Node 18）
& "C:\\Program Files\\Huawei\\DevEco Studio\\tools\\node\\node.exe" tools/run-tests.js

# 命令行构建未签名 HAP
$env:DEVECO_SDK_HOME="C:\\Program Files\\Huawei\\DevEco Studio\\sdk"
$env:JAVA_HOME="C:\\Program Files\\Huawei\\DevEco Studio\\jbr"
$env:Path="C:\\Program Files\\Huawei\\DevEco Studio\\tools\\node;$env:Path"
& "C:\\Program Files\\Huawei\\DevEco Studio\\tools\\hvigor\\bin\\hvigorw.bat" assembleHap `
  --mode module -p product=default -p buildMode=debug --no-daemon

# 使用真实学号、姓名、GitHub 账号与仓库链接重新生成报告
python tools/build_report.py <学号> <姓名> <GitHub账号> <仓库链接>''', '代码B.1 测试、构建与报告生成命令')

    enable_update_fields(doc)
    doc.save(str(OUT_PATH))
    print('REPORT_SAVED=' + str(OUT_PATH))


if __name__ == '__main__':
    build()