# Copy

Use for UI text or a report in Vietnamese or English. It builds on the global "plain technical language" rule in `AGENTS.md` and does not repeat it.

## Both languages

- Prefer simple, everyday words. Use a harder word only when it is really needed or it is the exact technical term. This is a preference, not a banned-word list.
- Write plain but not dumbed down. Keep the voice with concrete examples, varied sentence rhythm, and precision. Do not flatten the text into curt or robotic lines.
- Never replace a precise term with a long paraphrase.

## Vietnamese

Goal: natural, premium Vietnamese, not machine translation.

- Write the way a native product writer would: short sentences, active voice.
- Do not copy English sentence structure word for word.
- Keep technical terms Vietnamese users already say in English (commit, deploy, token, cache). Do not translate them awkwardly. They are the one exception to the no-mixing rule below.
- Use one term per concept across the whole product.
- When you address the user, say "bạn" every time. The product never calls itself "chúng tôi" or "tôi". Do not force "bạn" into strings that need no pronoun.
- Use sentence case, no ALL CAPS, no exclamation marks, and a calm tone.
- Buttons are verbs, such as "Lưu thay đổi".
- Errors say what happened in plain words, then the next step as an imperative: "Không lưu được. Kiểm tra kết nối mạng rồi thử lại."
- Do not write "Vui lòng", "Quý khách", or "tiến hành".
- Use vi-VN formats: dd/mm/yyyy, 24-hour time (14:30), dots for thousands and a comma for decimals (1.234,56), and ₫ after the number. VND amounts have no decimals (1.234.000 ₫).
- Write correct diacritics everywhere.
- Never mix English and Vietnamese in one label, except the kept technical terms above.

## Check

Before you commit UI text or send a report, reread every string against "Both languages" and fix it. Check each Vietnamese string against the Vietnamese section too. Search the user-visible Vietnamese strings, not code, for "Vui lòng", "Quý khách", "tiến hành", "!", and any VND amount without ₫. The `real-test` grader checks 10 strings, or all if fewer, split across each language the change uses, against the same rules. The author puts "sample strings against ui/copy.md" in the grader's kickoff.
