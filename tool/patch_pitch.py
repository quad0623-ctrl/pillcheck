"""Align PillCheck pitch claims with live server 0.11.3 and app 1.2.7."""
import re
import shutil
import zipfile
from pathlib import Path

src = Path(r"c:\Users\USER\Documents\카카오톡 받은 파일\PillCheck_Pitch.pptx")
dst = Path(r"c:\Users\USER\Documents\카카오톡 받은 파일\PillCheck_Pitch-2026-09-30.pptx")
desktop = Path(r"c:\Users\USER\Desktop\PillCheck_Pitch-2026-09-30.pptx")

replacements = {
    6: {
        "근거 2개 이상 일치할 때만 ‘확인됨’ — 없으면 이름을 표시하지 않습니다":
        "근거가 부족하면 확인된 이름 대신 후보를 보여 줍니다",
    },
    8: {
        "DUR 연동과 쉬운 말 안내": "DUR 연동 · 쉬운 말은 예정",
        "Interaction checks, explained in plain Korean":
        "Live DUR lookup. Plain-language cards are off",
        "쉬운 말로": "쉬운 말 예정",
        "이부프로펜 예시": "예시 · 서버 LLM 꺼짐",
    },
    9: {
        "Live demo · up to 4 pills per photo tested":
        "Live demo · 1–4 pills · allow 1–2 min",
        "0–25초": "1단계",
        "25–50초": "2단계",
        "50–60초": "3단계",
        "알약 1개당 약 ": "대기 포함 ",
        "1–1.5초": "1~2분",
        "어두운 바닥 · 바로 위에서 · 가까이":
        "어두운 바닥 · 바로 위 · 가까이 · 플래시 끄기",
    },
    10: {
        "Top-1": "스튜디오",
        "1–1.5": "2–15",
        "알약 1개당": "GPU · 대기는 더 김",
        "휴대폰 시험셋 없음 → 실사용 정확도 미측정":
        "휴대폰 구모델 28% · 시험셋 없음 · 99%는 스튜디오",
    },
    12: {
        "식별 약품 확대": "각인 검색",
        "진행 중 · 식약처 25,000종": "약 25,000종 · 사진 식별 아님",
    },
}


def replace_exact(xml: str, mapping: dict[str, str]) -> tuple[str, set[str]]:
    pattern = re.compile(r"(<a:t[^>]*>)(.*?)(</a:t>)")
    pending = dict(mapping)
    used: set[str] = set()

    def sub(match: re.Match[str]) -> str:
        text = match.group(2)
        if text in pending:
            new = pending.pop(text)
            used.add(text)
            return match.group(1) + new + match.group(3)
        return match.group(0)

    return pattern.sub(sub, xml), used


def patch_slide11(xml: str) -> str:
    pattern = re.compile(r"(<a:t[^>]*>)(.*?)(</a:t>)")
    state = {"mode": None, "count": 0}

    def sub(match: re.Match[str]) -> str:
        text = match.group(2)
        if text == "쉬운 말 설명":
            state["mode"] = "plain"
            state["count"] = 0
            return match.group(0)
        if state["mode"] == "plain":
            state["count"] += 1
            if state["count"] == 5 and text == "✓":
                state["mode"] = None
                return match.group(1) + "예정" + match.group(3)
            if state["count"] > 5:
                state["mode"] = None
        if text == "근거 부족 시 판정 보류":
            return match.group(1) + "근거 부족 시 후보" + match.group(3)
        return match.group(0)

    return pattern.sub(sub, xml)


tmpdir = Path(r"c:\Users\USER\pillcheck\build\_pitch_zip")
if tmpdir.exists():
    shutil.rmtree(tmpdir)
tmpdir.mkdir(parents=True)

with zipfile.ZipFile(src) as zin:
    zin.extractall(tmpdir)

for index, mapping in replacements.items():
    path = tmpdir / "ppt" / "slides" / f"slide{index}.xml"
    xml = path.read_text(encoding="utf-8")
    updated, used = replace_exact(xml, mapping)
    missing = set(mapping) - used
    if missing:
        raise SystemExit(f"slide {index} missing: {missing}")
    path.write_text(updated, encoding="utf-8")

slide11 = tmpdir / "ppt" / "slides" / "slide11.xml"
patched = patch_slide11(slide11.read_text(encoding="utf-8"))
if "예정" not in patched or "근거 부족 시 후보" not in patched:
    raise SystemExit("slide 11 patch failed")
slide11.write_text(patched, encoding="utf-8")

if dst.exists():
    dst.unlink()
files = [file for file in tmpdir.rglob("*") if file.is_file()]
files.sort(key=lambda file: (file.name != "[Content_Types].xml", file.relative_to(tmpdir).as_posix()))
with zipfile.ZipFile(dst, "w", compression=zipfile.ZIP_DEFLATED) as zout:
    for file in files:
        zout.write(file, file.relative_to(tmpdir).as_posix())

shutil.copy2(dst, desktop)
shutil.rmtree(tmpdir)
print(dst)
print(desktop)
