# Question bank schema

The bundled `question-bank.json` is an array of 500 original Class 1 Olympiad-style MCQs.

Each item includes:
- `id`: unique question ID
- `subject`: Maths, English, Science, General Knowledge, or Logical Reasoning
- `topic`: one of ten topics within that subject
- `difficulty`: Easy, Medium, or Hard practice filter label
- `sourceType`: Original
- `question`: prompt
- `options`: four answer options
- `correctAnswer`: zero-based index into `options`
- `explanation`: short explanation

Bank invariant: 5 subjects × 10 topics × 10 questions = 500 questions. Difficulty tags are learning/practice classifications; questions are not verified official past-paper items.
