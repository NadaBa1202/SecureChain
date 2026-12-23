from datetime import date
from fpdf import FPDF
from app.domain.models import Product

NAVY = (24, 37, 54)
CREAM = (240, 233, 220)
PAPER = (250, 246, 238)
RUST = (178, 84, 54)
GREEN = (78, 112, 74)
INK = (40, 40, 45)
GREY = (125, 118, 108)
LINE = (205, 196, 180)

TEXT = {
    "en": {
        "date": "REPORT OF", "title": "where has this\nproduct been?",
        "summary": "In short", "journey": "THE JOURNEY", "checks": "CHECKS",
        "ok": "No anomaly found.", "Authentic": "AUTHENTIC", "Suspect": "SUSPECT",
        "note": "The blockchain protects the history, not the physical object.",
    },
    "fr": {
        "date": "RAPPORT DU", "title": "d'où vient\nce produit ?",
        "summary": "En bref", "journey": "LE PARCOURS", "checks": "CONTRÔLES",
        "ok": "Aucune anomalie détectée.", "Authentic": "AUTHENTIQUE", "Suspect": "SUSPECT",
        "note": "La blockchain protège l'historique, pas l'objet lui-même.",
    },
}
ROLES_FR = {
    "manufacturer": "fabricant", "supplier": "fournisseur",
    "transporter": "transporteur", "distributor": "distributeur",
}
ANOMALIES_FR = {
    "A step is missing": "Une étape manque dans le parcours.",
    "Steps are in the wrong order": "Les étapes ne sont pas dans le bon ordre.",
    "A step is dated before the previous one": "Une étape est datée avant la précédente.",
}

def clean(text: str) -> str:
    # The built-in fonts only know Western European characters
    return text.replace("**", "").encode("cp1252", "replace").decode("cp1252")

class ReportPage(FPDF):
    def header(self):
        self.set_fill_color(*CREAM)
        self.rect(0, 0, 210, 297, "F")
        self.set_y(20)

class PdfReportRenderer:
    def render(self, product: Product, summary: str, lang: str) -> bytes:
        t = TEXT[lang]
        pdf = ReportPage(format="A4")
        pdf.core_fonts_encoding = "windows-1252"
        pdf.set_auto_page_break(True, margin=22)
        pdf.add_page()

        self._hero(pdf, product, t)
        self._summary_card(pdf, clean(summary), t)
        self._journey(pdf, product, t, lang)
        self._checks(pdf, product, t, lang)

        pdf.ln(6)
        pdf.set_font("Courier", "", 8)
        pdf.set_text_color(*GREY)
        pdf.cell(0, 5, clean(t["note"]), align="C")
        return bytes(pdf.output())

    def _hero(self, pdf, product, t):
        pdf.set_fill_color(*NAVY)
        pdf.rect(0, 0, 210, 100, "F")
        pdf.set_text_color(*CREAM)
        pdf.set_font("Times", "", 28)
        pdf.text(18, 24, "SecureChain")

        # status stamp
        color = RUST if product.status == "Suspect" else GREEN
        pdf.set_fill_color(*PAPER)
        pdf.rect(146, 13, 46, 15, "F", round_corners=True, corner_radius=2)
        pdf.set_text_color(*color)
        pdf.set_font("Courier", "B", 12)
        pdf.set_xy(146, 13)
        pdf.cell(46, 15, t[product.status], align="C")

        pdf.set_font("Courier", "", 10)
        pdf.set_text_color(214, 122, 90)
        pdf.text(18, 40, f"{t['date']} {date.today():%d/%m/%Y}")
        pdf.set_text_color(*CREAM)
        pdf.set_font("Times", "", 34)
        pdf.set_xy(17, 45)
        pdf.multi_cell(176, 13, clean(t["title"]), align="L")
        pdf.set_font("Courier", "", 11)
        pdf.text(18, 85, clean(f"{product.name}  ·  {product.code}"))

    def _summary_card(self, pdf, summary, t):
        pdf.set_font("Courier", "", 11)
        lines = pdf.multi_cell(162, 6, summary, dry_run=True, output="LINES")
        top, height = 92, 26 + 6 * len(lines)
        pdf.set_fill_color(*PAPER)
        pdf.rect(14, top, 182, height, "F", round_corners=True, corner_radius=4)

        pdf.set_text_color(*NAVY)
        pdf.set_font("Times", "", 18)
        pdf.text(24, top + 11, t["summary"])

        # ticket perforation with its two notches
        pdf.set_fill_color(*LINE)
        for x in range(22, 190, 3):
            pdf.ellipse(x, top + 16, 1, 1, "F")
        pdf.set_fill_color(*CREAM)
        for x in (10.5, 192.5):
            pdf.ellipse(x, top + 13, 7, 7, "F")

        pdf.set_font("Courier", "", 11)
        pdf.set_text_color(*INK)
        pdf.set_xy(24, top + 21)
        pdf.multi_cell(162, 6, summary, align="L", new_x="LMARGIN", new_y="NEXT")
        pdf.set_y(top + height + 8)

    def _heading(self, pdf, title):
        pdf.set_x(18)
        pdf.set_font("Courier", "B", 11)
        pdf.set_text_color(*NAVY)
        pdf.cell(0, 8, clean(title), new_x="LMARGIN", new_y="NEXT")

    def _journey(self, pdf, product, t, lang):
        self._heading(pdf, t["journey"])
        for number, step in enumerate(product.steps, 1):
            if pdf.will_page_break(25):
                pdf.add_page()
            y = pdf.get_y()
            pdf.set_fill_color(*PAPER)
            pdf.rect(14, y, 182, 22, "F", round_corners=True, corner_radius=3)
            pdf.set_fill_color(*NAVY)
            pdf.ellipse(20, y + 5, 12, 12, "F")
            pdf.set_font("Courier", "B", 11)
            pdf.set_text_color(*CREAM)
            pdf.set_xy(20, y + 5)
            pdf.cell(12, 12, str(number), align="C")

            role = ROLES_FR.get(step.role, step.role) if lang == "fr" else step.role
            pdf.set_font("Courier", "", 8)
            pdf.set_text_color(*GREY)
            pdf.text(39, y + 7, clean(f"{step.date:%d/%m/%Y} · {role.upper()}"))
            pdf.set_font("Times", "", 15)
            pdf.set_text_color(*INK)
            pdf.text(39, y + 15, clean(step.actor))

            # place, shown as a tag
            pdf.set_font("Courier", "", 9)
            place = clean(step.place.lower())
            width = pdf.get_string_width(place) + 8
            pdf.set_draw_color(*LINE)
            pdf.set_text_color(*GREY)
            pdf.rect(190 - width, y + 7.5, width, 7, "D", round_corners=True, corner_radius=3)
            pdf.set_xy(190 - width, y + 7.5)
            pdf.cell(width, 7, place, align="C")
            pdf.set_y(y + 25)

    def _checks(self, pdf, product, t, lang):
        if pdf.will_page_break(16 + 7 * max(len(product.anomalies), 1)):
            pdf.add_page()
        pdf.ln(3)
        self._heading(pdf, t["checks"])
        pdf.set_font("Times", "", 13)
        pdf.set_text_color(*(RUST if product.anomalies else GREEN))
        lines = product.anomalies or [t["ok"]]
        for line in lines:
            if lang == "fr":
                line = ANOMALIES_FR.get(line, line)
            pdf.set_x(18)
            pdf.cell(0, 7, clean(f"• {line}"), new_x="LMARGIN", new_y="NEXT")
