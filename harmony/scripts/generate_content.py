#!/usr/bin/env python3
"""Convert the upstream HowToCook Markdown library into typed ArkTS content."""

from __future__ import annotations

import hashlib
import json
import re
import shutil
import sys
from pathlib import Path
from typing import Any
from urllib.parse import unquote

from PIL import Image, ImageOps

HARMONY = Path(__file__).resolve().parents[1]
ROOT = HARMONY.parent
DISHES = ROOT / "dishes"
TIPS = ROOT / "tips"
MEDIA = HARMONY / "entry/src/main/resources/rawfile/images"
OUTPUT = HARMONY / "entry/src/main/ets/data/GeneratedContent.ets"

CATEGORY_ORDER = [
    ("meat_dish", "荤菜", "MEAT", "肉", "#D95D39", "火候与风味"),
    ("vegetable_dish", "素菜", "VEGETABLE", "素", "#52796F", "清爽日常"),
    ("aquatic", "水产", "SEAFOOD", "鲜", "#3D7A8C", "河鲜与海味"),
    ("staple", "主食", "STAPLE", "饭", "#B7832F", "米面与饱腹"),
    ("breakfast", "早餐", "BREAKFAST", "早", "#C77D4A", "从早晨开始"),
    ("soup", "汤粥", "SOUP", "汤", "#7C8B58", "慢煮一碗暖"),
    ("dessert", "甜点", "DESSERT", "甜", "#B96878", "一点甜"),
    ("drink", "饮品", "DRINK", "饮", "#56869B", "清凉与微醺"),
    ("condiment", "调味", "CONDIMENT", "酱", "#9A6B45", "味道的底色"),
    ("semi-finished", "半成品", "QUICK", "速", "#7A7280", "省时也好吃"),
]
CATEGORY_MAP = {x[0]: x for x in CATEGORY_ORDER}
IMAGE_SUFFIXES = {".jpg", ".jpeg", ".png", ".webp", ".gif", ".bmp"}
COMMENT_RE = re.compile(r"<!--.*?-->", re.S)
HEADING_RE = re.compile(r"^(#{1,4})\s+(.+?)\s*#*\s*$")
ORDERED_RE = re.compile(r"^(\s*)(\d+)[.)、]\s+(.*)$")
BULLET_RE = re.compile(r"^(\s*)[-*+]\s+(.*)$")
META_PREFIXES = ("预估烹饪难度", "预估卡路里", "预估时间", "预计时间")


def clean_inline(value: str) -> str:
    value = COMMENT_RE.sub("", value)
    value = re.sub(r"<br\s*/?>", "\n", value, flags=re.I)
    value = re.sub(r"</?[^>]+>", "", value)
    value = value.replace("**", "").replace("__", "").replace("~~", "")
    value = re.sub(r"(?<!\*)\*([^*]+)\*(?!\*)", r"\1", value)
    value = value.replace("`", "")
    value = re.sub(r"[ \t]+", " ", value)
    return value.strip()


def balanced_target(text: str, start: int, opening: str = "(", closing: str = ")") -> tuple[str, int] | None:
    """Return the content between balanced delimiters; start points at opening."""
    if start >= len(text) or text[start] != opening:
        return None
    depth = 0
    escaped = False
    for index in range(start, len(text)):
        char = text[index]
        if escaped:
            escaped = False
            continue
        if char == "\\":
            escaped = True
            continue
        if char == opening:
            depth += 1
        elif char == closing:
            depth -= 1
            if depth == 0:
                return text[start + 1:index], index + 1
    return None


def parse_inline(value: str) -> tuple[str, list[dict[str, Any]], list[str]]:
    """Extract links and image destinations while leaving readable plain text."""
    links: list[dict[str, Any]] = []
    images: list[str] = []
    output: list[str] = []
    cursor = 0
    index = 0
    while index < len(value):
        if value.startswith("![", index):
            label_end = value.find("]", index + 2)
            if label_end >= 0 and label_end + 1 < len(value) and value[label_end + 1] == "(":
                parsed = balanced_target(value, label_end + 1)
                if parsed:
                    destination, end = parsed
                    destination = destination.strip()
                    if destination.startswith("<") and ">" in destination:
                        destination = destination[1:destination.index(">")]
                    else:
                        destination = destination.split(' "')[0].split(" '")[0].strip()
                    images.append((destination, clean_inline(value[index + 2:label_end])))
                    output.append(value[cursor:index])
                    cursor = end
                    index = end
                    continue
        if value[index] == "[" and not value.startswith("![", index):
            label_end = value.find("]", index + 1)
            if label_end >= 0 and label_end + 1 < len(value) and value[label_end + 1] == "(":
                parsed = balanced_target(value, label_end + 1)
                if parsed:
                    destination, end = parsed
                    label = clean_inline(value[index + 1:label_end])
                    destination = destination.strip().strip("<>")
                    if destination and label:
                        links.append({"label": label, "target": destination, "recipeId": 0, "articleId": 0})
                        output.append(value[cursor:index])
                        output.append(label)
                        cursor = end
                        index = end
                        continue
        index += 1
    output.append(value[cursor:])
    text = clean_inline("".join(output))
    return text, links, images


def natural_key(path: Path) -> str:
    return str(path.relative_to(ROOT)).lower()


def asset_name(source: Path) -> str:
    digest = hashlib.sha1(natural_key(source).encode("utf-8")).hexdigest()[:18]
    return f"img_{digest}"


def prepare_image(source: Path) -> tuple[str, str]:
    name = asset_name(source)
    if source.suffix.lower() == ".svg":
        target = MEDIA / f"{name}.svg"
        shutil.copyfile(source, target)
        return name, name
    full_target = MEDIA / f"{name}.jpg"
    thumb_target = MEDIA / f"{name}_thumb.jpg"
    if not full_target.exists() or not thumb_target.exists():
        with Image.open(source) as original:
            image = ImageOps.exif_transpose(original)
            if image.mode not in ("RGB", "L"):
                rgba = image.convert("RGBA")
                background = Image.new("RGB", rgba.size, (247, 243, 234))
                background.paste(rgba, mask=rgba.getchannel("A"))
                image = background
            else:
                image = image.convert("RGB")
            full = image.copy()
            full.thumbnail((1440, 1440), Image.Resampling.LANCZOS)
            full.save(full_target, "JPEG", quality=84, optimize=True, progressive=True)
            thumb = image.copy()
            thumb.thumbnail((720, 720), Image.Resampling.LANCZOS)
            thumb.save(thumb_target, "JPEG", quality=82, optimize=True, progressive=True)
    return name, f"{name}_thumb"


def resolve_image(markdown_file: Path, destination: str) -> Path | None:
    path_part = unquote(destination.split("#")[0])
    if re.match(r"^[a-zA-Z][a-zA-Z0-9+.-]*://", path_part) or path_part.startswith("data:"):
        return None
    path = (markdown_file.parent / path_part).resolve()
    try:
        path.relative_to(ROOT.resolve())
    except ValueError:
        return None
    return path if path.is_file() else None


def section_kind(title: str) -> str:
    title = title.strip()
    if title in ("计算", "用量", "份量计算", "食材用量"):
        return "calculation"
    if title in ("操作", "制作步骤", "步骤", "开始制作", "烹饪过程", "制作过程", "做法"):
        return "operation"
    if title in ("附加内容", "备注", "注意事项", "小贴士", "提示", "参考资料", "成品", "上菜"):
        return "notes"
    if any(word in title for word in ("原料", "食材", "必备", "辅料", "配料", "工具", "准备")):
        return "ingredients"
    return "other"


class MarkdownParser:
    def __init__(self, file: Path, image_cache: dict[Path, tuple[str, str]]):
        self.file = file
        self.image_cache = image_cache
        self.counter = 0

    def block_id(self, prefix: str) -> str:
        self.counter += 1
        return f"{prefix}{self.counter}"

    def image(self, destination: str, caption: str) -> dict[str, str] | None:
        source = resolve_image(self.file, destination)
        if source is None or source.suffix.lower() not in IMAGE_SUFFIXES | {".svg"}:
            return None
        if source not in self.image_cache:
            self.image_cache[source] = prepare_image(source)
        full, thumb = self.image_cache[source]
        extension = ".svg" if source.suffix.lower() == ".svg" else ".jpg"
        return {"src": full + extension, "thumb": thumb + extension, "caption": caption}

    def parse(self, lines: list[str], kind: str) -> list[dict[str, Any]]:
        blocks: list[dict[str, Any]] = []
        last_step: dict[str, Any] | None = None
        index = 0
        while index < len(lines):
            raw = lines[index].rstrip()
            stripped = raw.strip()
            if not stripped or stripped == "---":
                index += 1
                continue
            if stripped.startswith("```"):
                code: list[str] = []
                index += 1
                while index < len(lines) and not lines[index].strip().startswith("```"):
                    code.append(lines[index])
                    index += 1
                index += 1
                blocks.append(self.make_block("paragraph", "\n".join(code), kind))
                last_step = None
                continue
            heading = HEADING_RE.match(stripped)
            if heading:
                level = len(heading.group(1))
                text, links, _ = parse_inline(heading.group(2))
                blocks.append({
                    "id": self.block_id("h"), "kind": "heading", "text": text,
                    "level": max(1, level - 1), "number": 0, "images": [],
                    "links": links, "rows": [],
                })
                last_step = None
                index += 1
                continue
            if stripped.startswith("|") and index + 1 < len(lines) and re.match(r"^\s*\|?\s*:?-{3,}", lines[index + 1]):
                table_lines = [stripped]
                index += 2
                while index < len(lines) and lines[index].strip().startswith("|"):
                    table_lines.append(lines[index].strip())
                    index += 1
                rows: list[list[str]] = []
                for table_line in table_lines:
                    cells = [x.strip() for x in table_line.strip("|").split("|")]
                    rows.append([parse_inline(cell)[0] for cell in cells])
                blocks.append({
                    "id": self.block_id("t"), "kind": "table", "text": "", "level": 0,
                    "number": 0, "images": [], "links": [], "rows": rows,
                })
                last_step = None
                continue
            ordered = ORDERED_RE.match(raw)
            bullet = BULLET_RE.match(raw)
            if ordered:
                indent = len(ordered.group(1).replace("\t", "  "))
                number = int(ordered.group(2))
                text, links, images = parse_inline(ordered.group(3))
                parsed_images = [x for x in (self.image(d, c) for d, c in images) if x]
                is_step = kind == "operation" and indent < 2
                block = {
                    "id": self.block_id("s" if is_step else "o"),
                    "kind": "step" if is_step else "ordered", "text": text,
                    "level": indent // 2, "number": number, "images": parsed_images,
                    "links": links, "rows": [],
                }
                blocks.append(block)
                last_step = block if is_step else None
                index += 1
                continue
            if bullet:
                indent = len(bullet.group(1).replace("\t", "  "))
                text, links, images = parse_inline(bullet.group(2))
                parsed_images = [x for x in (self.image(d, c) for d, c in images) if x]
                block = {
                    "id": self.block_id("b"), "kind": "bullet", "text": text,
                    "level": min(indent // 2, 3), "number": 0,
                    "images": parsed_images, "links": links, "rows": [],
                }
                blocks.append(block)
                last_step = None
                index += 1
                continue
            text, links, images = parse_inline(stripped)
            parsed_images = [x for x in (self.image(d, c) for d, c in images) if x]
            if not text and parsed_images and last_step is not None:
                last_step["images"].extend(parsed_images)
                index += 1
                continue
            if text or parsed_images:
                block = self.make_block("quote" if stripped.startswith(">") else "paragraph", text, kind)
                block["links"] = links
                block["images"] = parsed_images
                blocks.append(block)
            last_step = None
            index += 1
        return blocks

    def make_block(self, kind: str, text: str, section: str) -> dict[str, Any]:
        return {
            "id": self.block_id("p"), "kind": kind, "text": text, "level": 0,
            "number": 0, "images": [], "links": [], "rows": [],
        }


def split_sections(markdown: str) -> tuple[str, list[tuple[str, list[str]]], list[str]]:
    lines = COMMENT_RE.sub("", markdown).replace("\r\n", "\n").replace("\r", "\n").split("\n")
    title = ""
    title_match = re.search(r"^#\s+(.+)$", markdown, re.M)
    if title_match:
        title = clean_inline(title_match.group(1))
    preamble: list[str] = []
    sections: list[tuple[str, list[str]]] = []
    current_title = ""
    current_lines: list[str] = preamble
    found_h2 = False
    for line in lines:
        match = re.match(r"^##\s+(.+)$", line)
        if match:
            if found_h2:
                sections.append((current_title, current_lines))
            else:
                preamble = current_lines
            current_title = clean_inline(match.group(1))
            current_lines = []
            found_h2 = True
            continue
        if re.match(r"^#\s+", line):
            continue
        current_lines.append(line)
    if found_h2:
        sections.append((current_title, current_lines))
    return title, sections, preamble


def first_paragraph(lines: list[str]) -> str:
    for line in lines:
        stripped = line.strip()
        if not stripped or stripped.startswith("#") or stripped.startswith("![") or stripped.startswith("|"):
            continue
        if any(stripped.startswith(prefix) for prefix in META_PREFIXES):
            continue
        text, _, _ = parse_inline(stripped)
        if text and not text.startswith("如果您遵循"):
            return text
    return ""


def extract_meta(lines: list[str]) -> tuple[int, int, str, int, str]:
    joined = "\n".join(lines)
    difficulty_match = re.search(r"预估烹饪难度[：:]\s*([★☆⭐]+)", joined)
    difficulty = difficulty_match.group(1).count("★") if difficulty_match else 1
    calorie_match = re.search(r"预估卡路里[：:]\s*[约大约]?\s*(\d+)", joined)
    calories = int(calorie_match.group(1)) if calorie_match else 0
    duration = ""
    minutes = 0
    summary = first_paragraph(lines)
    duration_pattern = re.compile(r"(\d+(?:\.\d+)?|[一二两三四五六七八九十百]+)\s*(个)?(小时|分钟)")
    candidates = list(duration_pattern.finditer(summary))
    if candidates:
        chosen = candidates[-1]
        for match in candidates:
            prefix = summary[max(0, match.start() - 10):match.start()]
            if "全程" in prefix or "总共" in prefix or "大约需要" in prefix or "约需" in prefix:
                chosen = match
                break
        value = chosen.group(1)
        unit = chosen.group(3)
        if value.isdigit():
            number = float(value)
        else:
            number = chinese_number(value)
        if unit == "小时":
            number *= 60
            duration = f"{chosen.group(1)} 小时"
        else:
            duration = f"{chosen.group(1)} 分钟"
        minutes = int(number)
    serving = ""
    serving_match = re.search(r"一份正好够\s*(\d+)\s*个人", joined)
    if serving_match:
        serving = f"{serving_match.group(1)} 人份"
    else:
        serving_match = re.search(r"(?:建议\s*)?(\d+\s*[-–—~至]\s*\d+)\s*人份", joined)
        if serving_match:
            serving = f"{serving_match.group(1)} 人份"
        else:
            serving_match = re.search(r"够\s*(\d+)\s*个人吃", joined)
            if serving_match:
                serving = f"{serving_match.group(1)} 人份"
    return min(5, max(1, difficulty)), calories, duration, minutes, serving


def chinese_number(value: str) -> int:
    if value == "两":
        return 2
    if "十" in value:
        left, _, right = value.partition("十")
        tens = {"": 1, "一": 1, "二": 2, "两": 2, "三": 3, "四": 4, "五": 5, "六": 6, "七": 7, "八": 8, "九": 9}.get(left, 1)
        ones = {"": 0, "一": 1, "二": 2, "三": 3, "四": 4, "五": 5, "六": 6, "七": 7, "八": 8, "九": 9}.get(right, 0)
        return tens * 10 + ones
    return {"一": 1, "二": 2, "两": 2, "三": 3, "四": 4, "五": 5, "六": 6, "七": 7, "八": 8, "九": 9}.get(value, 0)


def plain_blocks_text(blocks: list[dict[str, Any]]) -> str:
    parts: list[str] = []
    for block in blocks:
        if block["text"]:
            parts.append(block["text"])
        for row in block["rows"]:
            parts.extend(row)
        for link in block["links"]:
            parts.append(link["label"])
    return "\n".join(parts)


def extract_ingredients(blocks: list[dict[str, Any]]) -> list[str]:
    ingredients: list[str] = []
    for block in blocks:
        if block["kind"] in ("bullet", "ordered", "paragraph") and block["text"]:
            prefix = "— " if block["level"] > 0 else ""
            ingredients.append(prefix + block["text"])
        elif block["kind"] == "table":
            for row in block["rows"][1:] if len(block["rows"]) > 1 else block["rows"]:
                if row:
                    ingredients.append(" ".join(x for x in row if x))
    return ingredients


def collect_candidate_images(file: Path, referenced: list[str]) -> list[Path]:
    candidates: list[Path] = []
    for destination in referenced:
        source = resolve_image(file, destination)
        if source:
            candidates.append(source)
    try:
        for source in sorted(file.parent.rglob("*"), key=lambda x: natural_key(x)):
            if source.is_file() and source.suffix.lower() in IMAGE_SUFFIXES and source not in candidates:
                candidates.append(source)
    except OSError:
        pass
    return candidates


def main() -> int:
    if not DISHES.is_dir():
        print(f"Cannot find dishes directory: {DISHES}", file=sys.stderr)
        return 1
    MEDIA.mkdir(parents=True, exist_ok=True)
    for old in MEDIA.glob("img_*"):
        if old.is_file():
            old.unlink()

    files: list[tuple[str, Path]] = []
    for category, *_ in CATEGORY_ORDER:
        category_dir = DISHES / category
        if category_dir.is_dir():
            for file in category_dir.rglob("*.md"):
                files.append((category, file))
    files.sort(key=lambda item: (CATEGORY_ORDER.index(next(x for x in CATEGORY_ORDER if x[0] == item[0])), natural_key(item[1])))

    image_cache: dict[Path, tuple[str, str]] = {}
    recipes: list[dict[str, Any]] = []
    path_to_recipe: dict[str, int] = {}
    known_names = {
        "西红柿炒鸡蛋", "宫保鸡丁", "麻婆豆腐", "清蒸鲈鱼", "可乐鸡翅",
        "糖醋排骨", "日式咖喱饭", "韩式拌饭", "红烧肉", "鱼香肉丝",
        "酸辣土豆丝", "水煮牛肉", "扬州炒饭", "葱油拌面", "提拉米苏",
    }

    for recipe_id, (category, file) in enumerate(files, 1):
        raw = file.read_text(encoding="utf-8", errors="replace")
        title, sections, preamble = split_sections(raw)
        name = re.sub(r"的做法$", "", title or file.stem).strip()
        parser = MarkdownParser(file, image_cache)
        preamble_blocks = parser.parse(preamble, "intro")
        grouped: dict[str, list[dict[str, Any]]] = {
            "ingredients": [], "calculation": [], "operation": [], "notes": [], "other": []
        }
        for section_title, lines in sections:
            kind = section_kind(section_title)
            parsed = parser.parse(lines, kind)
            if kind == "other" and section_title not in ("工具",):
                grouped["notes"].append({
                    "id": parser.block_id("sh"), "kind": "heading", "text": section_title,
                    "level": 2, "number": 0, "images": [], "links": [], "rows": [],
                })
            grouped[kind].extend(parsed)

        all_preamble_images = [img for block in preamble_blocks for img in block["images"]]
        if not all_preamble_images:
            all_preamble_images = [img for blocks in grouped.values() for block in blocks for img in block["images"]]
        referenced_destinations = []
        for block in preamble_blocks:
            for image in block["images"]:
                pass
        # Folder images are used only as covers when the Markdown has no usable image.
        if all_preamble_images:
            cover = all_preamble_images[0]
        else:
            candidates = collect_candidate_images(file, [])
            cover = None
            if candidates:
                full, thumb = prepare_image(candidates[0])
                cover = {"src": full + ".jpg", "thumb": thumb + ".jpg", "caption": name}

        difficulty, calories, duration, minutes, serving = extract_meta(preamble + [line for _, lines in sections for line in lines[:8]])
        summary = first_paragraph(preamble)
        if not summary:
            summary = first_paragraph([line for _, lines in sections for line in lines])
        ingredients = extract_ingredients(grouped["ingredients"])
        if not ingredients:
            for section_title, lines in sections:
                if section_title in ("原料", "主料", "辅料"):
                    ingredients = extract_ingredients(parser.parse(lines, "ingredients"))
                    break
        operation = grouped["operation"]
        if not any(block["kind"] == "step" for block in operation):
            for section_title, lines in sections:
                if "步骤" in section_title or "操作" in section_title or "制作" in section_title:
                    operation.extend(parser.parse(lines, "operation"))
        notes = grouped["notes"] + grouped["other"]
        search_parts = [name, category, summary, plain_blocks_text(grouped["ingredients"]),
                        plain_blocks_text(grouped["calculation"]), plain_blocks_text(operation),
                        plain_blocks_text(notes)]
        recipe = {
            "id": recipe_id,
            "name": name,
            "title": title or f"{name}的做法",
            "category": category,
            "summary": summary,
            "difficulty": difficulty,
            "calories": calories,
            "duration": duration,
            "minutes": minutes,
            "servings": serving or "按配方准备",
            "cover": cover["thumb"] if cover else "",
            "coverFull": cover["src"] if cover else "",
            "gallery": all_preamble_images,
            "ingredients": ingredients,
            "calculation": grouped["calculation"],
            "blocks": operation,
            "notes": notes,
            "sourcePath": str(file.relative_to(ROOT)).replace("\\", "/"),
            "featured": name in known_names and bool(cover),
            "search": " ".join(search_parts).lower(),
        }
        recipes.append(recipe)
        path_to_recipe[str(file.resolve())] = recipe_id

    tips: list[dict[str, Any]] = []
    path_to_article: dict[str, int] = {}
    tip_files = sorted(TIPS.rglob("*.md"), key=natural_key) if TIPS.is_dir() else []
    for article_id, file in enumerate(tip_files, 1):
        raw = file.read_text(encoding="utf-8", errors="replace")
        title, sections, preamble = split_sections(raw)
        parser = MarkdownParser(file, image_cache)
        blocks = parser.parse(preamble, "intro")
        for section_title, lines in sections:
            if section_title:
                blocks.append({
                    "id": parser.block_id("h"), "kind": "heading", "text": section_title,
                    "level": 2, "number": 0, "images": [], "links": [], "rows": [],
                })
            blocks.extend(parser.parse(lines, "notes"))
        images = [img for block in blocks for img in block["images"]]
        group = file.parent.name
        if group == "advanced":
            tip_category = "进阶技巧"
            tip_mark = "进"
        elif group == "learn":
            tip_category = "基础课堂"
            tip_mark = "学"
        else:
            tip_category = "厨房准备"
            tip_mark = "备"
        summary = first_paragraph(preamble)
        article = {
            "id": article_id,
            "title": title or file.stem,
            "category": tip_category,
            "mark": tip_mark,
            "summary": summary,
            "cover": images[0]["thumb"] if images else "",
            "blocks": blocks,
            "sourcePath": str(file.relative_to(ROOT)).replace("\\", "/"),
            "search": " ".join([title, summary, plain_blocks_text(blocks)]).lower(),
        }
        tips.append(article)
        path_to_article[str(file.resolve())] = article_id

    # Resolve internal Markdown links after every source file has an ID.
    for item in recipes + tips:
        source = (ROOT / item["sourcePath"]).resolve()
        all_blocks: list[dict[str, Any]] = []
        if "blocks" in item:
            all_blocks.extend(item["blocks"])
        if "calculation" in item:
            all_blocks.extend(item["calculation"])
        if "notes" in item:
            all_blocks.extend(item["notes"])
        for block in all_blocks:
            for link in block["links"]:
                target = link["target"]
                if re.match(r"^[a-zA-Z][a-zA-Z0-9+.-]*://", target) or target.startswith("#"):
                    continue
                target_path = unquote(target.split("#")[0])
                if not target_path:
                    continue
                resolved = str((source.parent / target_path).resolve())
                if resolved in path_to_recipe:
                    link["recipeId"] = path_to_recipe[resolved]
                elif resolved in path_to_article:
                    link["articleId"] = path_to_article[resolved]

    categories = [
        {
            "key": key, "name": name, "english": english, "mark": mark,
            "color": color, "description": description,
        }
        for key, name, english, mark, color, description in CATEGORY_ORDER
        if any(recipe["category"] == key for recipe in recipes)
    ]
    payload = {
        "categories": categories,
        "recipes": recipes,
        "articles": tips,
        "generatedFrom": "HowToCook Markdown content; do not edit by hand.",
    }
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT.write_text(
        "// Generated by scripts/generate_content.py. Do not edit directly.\n"
        "import { CategoryInfo, Recipe, TipArticle } from '../models/Models';\n\n"
        f"export const CATEGORIES: CategoryInfo[] = {json.dumps(categories, ensure_ascii=False, indent=2)};\n\n"
        f"export const RECIPES: Recipe[] = {json.dumps(recipes, ensure_ascii=False, indent=2)};\n\n"
        f"export const ARTICLES: TipArticle[] = {json.dumps(tips, ensure_ascii=False, indent=2)};\n",
        encoding="utf-8",
    )
    total_images = len(image_cache)
    try:
        from fontTools import subset
        from fontTools.ttLib import TTFont
        font_source = Path("/usr/share/fonts/opentype/noto/NotoSerifCJK-Medium.ttc")
        if font_source.exists():
            font_text = "".join(str(item) for item in recipes) + "".join(str(item) for item in tips)
            ets_root = HARMONY / "entry/src/main/ets"
            for ets_file in ets_root.rglob("*.ets"):
                if ets_file.name != OUTPUT.name:
                    font_text += ets_file.read_text(encoding="utf-8", errors="replace")
            font = TTFont(font_source, fontNumber=2)
            options = subset.Options()
            options.desubroutinize = True
            subsetter = subset.Subsetter(options=options)
            subsetter.populate(text=font_text)
            subsetter.subset(font)
            for record in font["name"].names:
                if record.nameID in (1, 3, 4, 6, 16, 17):
                    values = {1: "Cook Serif", 3: "CookSerif-1.0", 4: "Cook Serif Medium",
                              6: "CookSerif-Medium", 16: "Cook Serif", 17: "Medium"}
                    value = values[record.nameID]
                    try:
                        record.string = value.encode(record.getEncoding(), errors="replace")
                    except Exception:
                        pass
            font.flavor = None
            font.save(HARMONY / "entry/src/main/resources/rawfile/fonts/recipe-serif.otf")
            font.close()
            print("Generated Chinese display font subset")
    except Exception as error:
        print(f"Font subset skipped: {error}")
    print(f"Generated {len(recipes)} recipes, {len(tips)} articles, {total_images} images")
    print(f"Data: {OUTPUT.stat().st_size / 1024:.0f} KiB; media: {sum(x.stat().st_size for x in MEDIA.glob('img_*')) / 1048576:.1f} MiB")
    missing_steps = [recipe["name"] for recipe in recipes if not any(b["kind"] == "step" for b in recipe["blocks"])]
    missing_ingredients = [recipe["name"] for recipe in recipes if not recipe["ingredients"]]
    no_cover = sum(1 for recipe in recipes if not recipe["cover"])
    unresolved = sum(1 for recipe in recipes for group in (recipe["blocks"], recipe["calculation"], recipe["notes"]) for block in group for link in block["links"] if link["target"].endswith(".md") and not link["recipeId"] and not link["articleId"] and not re.match(r"^https?://", link["target"]))
    print(f"Validation: no steps={len(missing_steps)} {missing_steps[:12]}; no ingredients={len(missing_ingredients)} {missing_ingredients[:12]}; no cover={no_cover}; unresolved internal links={unresolved}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
