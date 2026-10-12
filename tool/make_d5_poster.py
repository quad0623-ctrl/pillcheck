"""D5 exhibition poster 960×1680 from academy template."""
from __future__ import annotations

from pathlib import Path

from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.text import MSO_ANCHOR, PP_ALIGN
from pptx.util import Emu, Pt

TEMPLATE = Path(
    r"c:\Users\USER\Documents\카카오톡 받은 파일\D5 청년인재 혁신아카데미 양식_960X1680.pptx"
)
OUT = Path(
    r"c:\Users\USER\Documents\카카오톡 받은 파일\PillCheck_전시포스터_D5_960x1680.pptx"
)
DESKTOP = Path(r"c:\Users\USER\Desktop\PillCheck_전시포스터_D5_960x1680.pptx")

BG = RGBColor(0x0A, 0x0A, 0x0A)
INK = RGBColor(0xFF, 0xFF, 0xFF)
BODY = RGBColor(0xE5, 0xE7, 0xEB)
MUTED = RGBColor(0x9C, 0xA3, 0xAF)
TEAL = RGBColor(0x2D, 0xD4, 0xBF)
DEEP = RGBColor(0x0F, 0x76, 0x6E)
GOLD = RGBColor(0xF3, 0xD4, 0x8A)


def _clear_slide(slide) -> None:
    for shape in list(slide.shapes):
        el = shape._element
        el.getparent().remove(el)


def _box(slide, left, top, width, height, fill=None, line=None):
    shape = slide.shapes.add_shape(1, left, top, width, height)  # MSO_SHAPE.RECTANGLE
    shape.line.fill.background()
    if fill:
        shape.fill.solid()
        shape.fill.fore_color.rgb = fill
    else:
        shape.fill.background()
    if line:
        shape.line.color.rgb = line
        shape.line.width = Pt(1.5)
    return shape


def _text(
    slide,
    left,
    top,
    width,
    height,
    text: str,
    *,
    size=18,
    bold=False,
    color=BODY,
    align=PP_ALIGN.LEFT,
    font="맑은 고딕",
):
    tb = slide.shapes.add_textbox(left, top, width, height)
    tf = tb.text_frame
    tf.word_wrap = True
    tf.vertical_anchor = MSO_ANCHOR.TOP
    p = tf.paragraphs[0]
    p.alignment = align
    run = p.add_run()
    run.text = text
    run.font.name = font
    run.font.size = Pt(size)
    run.font.bold = bold
    run.font.color.rgb = color
    return tb


def _bullets(slide, left, top, width, height, lines: list[str], size=16):
    tb = slide.shapes.add_textbox(left, top, width, height)
    tf = tb.text_frame
    tf.word_wrap = True
    for i, line in enumerate(lines):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.text = line
        p.level = 0
        p.space_after = Pt(6)
        p.font.name = "맑은 고딕"
        p.font.size = Pt(size)
        p.font.color.rgb = BODY
    return tb


def build() -> None:
    prs = Presentation(str(TEMPLATE))
    slide = prs.slides[0]
    _clear_slide(slide)

    w = prs.slide_width
    h = prs.slide_height
    m = Emu(int(w * 0.06))

    _box(slide, 0, 0, w, h, fill=BG)
    band_h = Emu(int(h * 0.055))
    _box(slide, 0, 0, w, band_h, fill=DEEP)
    _text(
        slide,
        m,
        Emu(int(h * 0.012)),
        w - 2 * m,
        band_h,
        "계명대 D5 청년인재 혁신아카데미 · 산학프로젝트 전시",
        size=14,
        bold=True,
        color=INK,
        align=PP_ALIGN.CENTER,
    )

    _text(
        slide,
        m,
        Emu(int(h * 0.075)),
        w - 2 * m,
        Emu(int(h * 0.12)),
        "PillCheck",
        size=54,
        bold=True,
        color=INK,
        align=PP_ALIGN.CENTER,
    )
    _text(
        slide,
        m,
        Emu(int(h * 0.155)),
        w - 2 * m,
        Emu(int(h * 0.05)),
        "가제 · 알약 사진 참고 식별 앱",
        size=20,
        color=TEAL,
        align=PP_ALIGN.CENTER,
    )
    _text(
        slide,
        m,
        Emu(int(h * 0.205)),
        w - 2 * m,
        Emu(int(h * 0.06)),
        "손에 든 알약을 촬영하면 AI가 후보를 보여 주고,\n식약 DUR로 복용 참고 정보를 함께 확인합니다.",
        size=17,
        color=BODY,
        align=PP_ALIGN.CENTER,
    )

    card_w = w - 2 * m
    y = int(h * 0.28)
    card_h = Emu(int(h * 0.19))
    _box(slide, m, y, card_w, card_h, fill=RGBColor(0x14, 0x14, 0x14), line=TEAL)
    _text(
        slide,
        m + Emu(20000),
        y + Emu(12000),
        card_w - Emu(40000),
        Emu(int(h * 0.04)),
        "무엇을 만들었나",
        size=20,
        bold=True,
        color=TEAL,
    )
    _bullets(
        slide,
        m + Emu(20000),
        y + Emu(int(h * 0.055)),
        card_w - Emu(40000),
        card_h - Emu(int(h * 0.06)),
        [
            "· Flutter 앱(Android) + GPU 서버 API · 사진 4,519종 식별 기준",
            "· 확인·후보·미식별 구분 · DUR 조회 · 6개국어 UI",
            "· 진단·처방 대체 아님 — 복용 전 약사·의사 확인용 참고 도구",
        ],
        size=15,
    )

    y2 = y + card_h + Emu(int(h * 0.025))
    _box(slide, m, y2, card_w, card_h, fill=RGBColor(0x14, 0x14, 0x14), line=TEAL)
    _text(
        slide,
        m + Emu(20000),
        y2 + Emu(12000),
        card_w - Emu(40000),
        Emu(int(h * 0.04)),
        "무엇을 배웠나",
        size=20,
        bold=True,
        color=TEAL,
    )
    _bullets(
        slide,
        m + Emu(20000),
        y2 + Emu(int(h * 0.055)),
        card_w - Emu(40000),
        card_h - Emu(int(h * 0.06)),
        [
            "· 라벨링·크롭·CNN 전이학습으로 ‘데이터→모델’ 흐름",
            "· 제조 AI·API 연동·로컬 LLM·추천 — 현장 서비스 관점",
            "· 정확도 숫자보다 틀렸을 때의 비용·고지·후보 UX",
        ],
        size=15,
    )

    y3 = y2 + card_h + Emu(int(h * 0.025))
    _box(slide, m, y3, card_w, card_h, fill=RGBColor(0x14, 0x14, 0x14), line=TEAL)
    _text(
        slide,
        m + Emu(20000),
        y3 + Emu(12000),
        card_w - Emu(40000),
        Emu(int(h * 0.04)),
        "앞으로",
        size=20,
        bold=True,
        color=TEAL,
    )
    _bullets(
        slide,
        m + Emu(20000),
        y3 + Emu(int(h * 0.055)),
        card_w - Emu(40000),
        card_h - Emu(int(h * 0.06)),
        [
            "· 휴대폰 실사용 검증 · Play 스토어 출시 · iOS·PWA 준비",
            "· 파트너 서버와 앱·웹 UI 동기화 · 시연·현장 피드백 반영",
        ],
        size=15,
    )

    foot_y = int(h * 0.88)
    _text(
        slide,
        m,
        foot_y,
        card_w,
        Emu(int(h * 0.05)),
        "Team SD  ·  UX·앱 · 유시안  ·  AI·서버 · 파트너",
        size=14,
        color=MUTED,
        align=PP_ALIGN.CENTER,
    )
    _text(
        slide,
        m,
        foot_y + Emu(int(h * 0.035)),
        card_w,
        Emu(int(h * 0.04)),
        "kr.sianlab.pillcheck  ·  참고용 서비스",
        size=13,
        color=MUTED,
        align=PP_ALIGN.CENTER,
    )
    _text(
        slide,
        m,
        Emu(int(h * 0.945)),
        card_w,
        Emu(int(h * 0.035)),
        "※ 99%·1.5초·쉬운 말 DUR 등은 스튜디오·로드맵 기준 — 포스터·앱은 서버 사실만 표기",
        size=11,
        color=GOLD,
        align=PP_ALIGN.CENTER,
    )

    prs.save(str(OUT))
    import shutil

    shutil.copy2(OUT, DESKTOP)
    print("saved", OUT)
    print("copied", DESKTOP)


if __name__ == "__main__":
    build()
