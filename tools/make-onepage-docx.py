"""Build resume-onepage.docx from resume-onepage.html so the Word copy matches the page.

Needs python-docx and beautifulsoup4:
    python tools/make-onepage-docx.py
"""
from pathlib import Path

from bs4 import BeautifulSoup, NavigableString
from docx import Document
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn
from docx.shared import Inches, Pt, RGBColor

ROOT = Path(__file__).resolve().parent.parent
BLUE = "2B5D93"
HEAD = RGBColor(0x1F, 0x4A, 0x78)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)
FONT = "Calibri"


def shade(cell, hex_color):
    tcPr = cell._tc.get_or_add_tcPr()
    shd = OxmlElement("w:shd")
    shd.set(qn("w:val"), "clear")
    shd.set(qn("w:color"), "auto")
    shd.set(qn("w:fill"), hex_color)
    tcPr.append(shd)


def no_borders(table):
    tblPr = table._tbl.tblPr
    borders = OxmlElement("w:tblBorders")
    for side in ("top", "left", "bottom", "right", "insideH", "insideV"):
        el = OxmlElement(f"w:{side}")
        el.set(qn("w:val"), "nil")
        borders.append(el)
    tblPr.append(borders)


def cell_margins(cell, top=0, bottom=0, left=0, right=0):
    tcPr = cell._tc.get_or_add_tcPr()
    mar = OxmlElement("w:tcMar")
    for side, val in (("top", top), ("bottom", bottom), ("start", left), ("end", right)):
        el = OxmlElement(f"w:{side}")
        el.set(qn("w:w"), str(int(val * 1440)))
        el.set(qn("w:type"), "dxa")
        mar.append(el)
    tcPr.append(mar)


def para(cell, size, color=None, bold=False, space_after=2, align=None, first=False):
    p = cell.paragraphs[0] if first else cell.add_paragraph()
    p.paragraph_format.space_after = Pt(space_after)
    p.paragraph_format.space_before = Pt(0)
    p.paragraph_format.line_spacing = 1.08
    if align is not None:
        p.alignment = align
    p._size, p._color, p._bold = size, color, bold
    return p


def run(p, text, bold=None):
    r = p.add_run(text)
    r.font.name = FONT
    r.font.size = Pt(p._size)
    r.bold = p._bold if bold is None else bold
    if p._color is not None:
        r.font.color.rgb = p._color
    return r


def runs_from(p, node):
    """Copy text from an HTML node, keeping <b> as bold."""
    for child in node.children:
        if isinstance(child, NavigableString):
            text = " ".join(str(child).split())
            if str(child)[:1].isspace() and text:
                text = " " + text
            if str(child)[-1:].isspace() and text:
                text += " "
            if text:
                run(p, text)
        elif child.name == "b":
            run(p, child.get_text(" ", strip=True), bold=True)
        elif child.name == "br":
            p.add_run().add_break()
        else:
            runs_from(p, child)


def bullet(cell, node, size, color=None):
    p = para(cell, size, color, space_after=2)
    p.paragraph_format.left_indent = Inches(0.16)
    p.paragraph_format.first_line_indent = Inches(-0.13)
    run(p, "•  ")
    runs_from(p, node)
    return p


def main():
    soup = BeautifulSoup((ROOT / "resume-onepage.html").read_text(encoding="utf-8"), "html.parser")
    side, main_col = soup.select_one("aside.side"), soup.select_one("div.main")

    doc = Document()
    sec = doc.sections[0]
    sec.page_width, sec.page_height = Inches(8.5), Inches(11)
    sec.left_margin = sec.right_margin = Inches(0.35)
    sec.top_margin = sec.bottom_margin = Inches(0.35)

    table = doc.add_table(rows=1, cols=2)
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False
    no_borders(table)
    row = table.rows[0]
    row.height = Inches(9.7)
    left, right = row.cells
    left.width, right.width = Inches(2.65), Inches(5.15)
    shade(left, BLUE)
    cell_margins(left, 0.25, 0.2, 0.18, 0.15)
    cell_margins(right, 0.2, 0.1, 0.25, 0.05)

    # ---- sidebar ----
    from docx.enum.text import WD_ALIGN_PARAGRAPH as AL
    ident = side.select_one(".id")
    p = para(left, 16, WHITE, bold=True, align=AL.CENTER, first=True)
    run(p, ident.h1.get_text(strip=True).upper())
    p = para(left, 11.5, WHITE, bold=True, align=AL.CENTER, space_after=4)
    run(p, ident.select_one(".title").get_text(strip=True))
    for c in ident.select(".contact"):
        p = para(left, 9, WHITE, align=AL.CENTER, space_after=1)
        run(p, " ".join(c.get_text(" ").replace("\xa0", " ").split()).replace("LinkedIn", "linkedin.com/in/sudharayarao"))
    for h2 in side.find_all("h2"):
        p = para(left, 12, WHITE, bold=True, space_after=3)
        p.paragraph_format.space_before = Pt(10)
        run(p, h2.get_text(strip=True))
        for li in h2.find_next_sibling("ul").find_all("li"):
            bullet(left, li, 9.3, WHITE).paragraph_format.space_after = Pt(4)

    # ---- main column ----
    first = True
    for section in main_col.find_all("section"):
        p = para(right, 14, HEAD, bold=True, space_after=3, first=first)
        if not first:
            p.paragraph_format.space_before = Pt(8)
        first = False
        run(p, section.h2.get_text(strip=True))
        for el in section.find_all(["p", "div"], recursive=False):
            if el.name == "p":
                p = para(right, 10.3, space_after=4)
                runs_from(p, el)
            elif "job" in el.get("class", []):
                p = para(right, 10.8, HEAD, bold=True, space_after=2)
                run(p, " ".join(el.select_one(".job-head").get_text(" ").split()))
                for li in el.find_all("li"):
                    bullet(right, li, 10.3)

    # Word always ends a document with a paragraph after the table; shrink it so it stays on page 1.
    tail = doc.add_paragraph().paragraph_format
    tail.space_after = tail.space_before = Pt(0)
    tail.line_spacing = Pt(1)

    out = ROOT / "resume-onepage.docx"
    doc.core_properties.author = "Sudha Rayarao"
    doc.core_properties.title = "Sudha Rayarao - Resume"
    doc.save(out)
    print(out)


if __name__ == "__main__":
    main()
