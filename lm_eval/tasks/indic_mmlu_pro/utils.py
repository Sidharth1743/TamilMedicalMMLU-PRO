from functools import partial


choices = ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J"]


def doc_to_text(doc) -> str:
    prompt = "Question: " + doc["question"] + "\nOptions:\n"
    for i, opt in enumerate(doc["options"]):
        prompt += "{}. {}\n".format(choices[i], opt)
    prompt += "Answer:"
    return prompt


def process_docs(dataset, category):
    return dataset.filter(lambda x: x["category"].strip() == category)


# Tamil category names
process_health = partial(process_docs, category="ஆரோக்கியம்")
process_biology = partial(process_docs, category="உயிரியல்")
process_physics = partial(process_docs, category="இயற்பியல்")
process_chemistry = partial(process_docs, category="வேதியியல்")
process_math = partial(process_docs, category="கணிதம்")
process_computer_science = partial(process_docs, category="கணினி அறிவியல்")
process_engineering = partial(process_docs, category="பொறியியல்")
process_economics = partial(process_docs, category="பொருளாதாரம்")
process_law = partial(process_docs, category="சட்டம்")
process_business = partial(process_docs, category="வணிகம்")
process_psychology = partial(process_docs, category="உளவியல்")
process_philosophy = partial(process_docs, category="தத்துவம்")
process_history = partial(process_docs, category="வரலாறு.")
process_other = partial(process_docs, category="மற்றவை")
