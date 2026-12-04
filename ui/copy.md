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
- When you address the user, say "bạn" every time; use no pronoun for the product, and do not force "bạn" into strings that need no pronoun.
- Use sentence case, no ALL CAPS, no exclamation marks, and a calm tone.
- Buttons are verbs, such as "Lưu thay đổi".
- Errors say what happened and what to do next, in the imperative: "Không lưu được. Kiểm tra kết nối mạng rồi thử lại."
- Do not write "Vui lòng", "Quý khách", or "tiến hành" unless the context is formal.
- Use vi-VN formats: dd/mm/yyyy, dots for thousands and a comma for decimals (1.234,56), and ₫ after the number. VND amounts have no decimals (1.234.000 ₫).
- Write correct diacritics everywhere.
- Never mix English and Vietnamese in one label, except the kept technical terms above.

## Check

Before you answer, reread every string against both parts and fix it. For Vietnamese text, also search it for "Vui lòng", "Quý khách", "tiến hành", "!", and any price without ₫. The `real-test` grader samples up to 10 strings in the language the change uses and checks them against both parts (Vietnamese strings also against the Vietnamese section).
