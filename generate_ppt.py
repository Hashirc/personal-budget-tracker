from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.enum.text import PP_ALIGN
from datetime import datetime

prs = Presentation()

def add_slide(title_text, content_items):
    slide_layout = prs.slide_layouts[1] # standard title and content
    slide = prs.slides.add_slide(slide_layout)
    title = slide.shapes.title
    title.text = title_text
    
    # Format Title
    for paragraph in title.text_frame.paragraphs:
        for run in paragraph.runs:
            run.font.name = 'Arial'
            run.font.size = Pt(36)
            run.font.bold = True
            
    content = slide.placeholders[1]
    tf = content.text_frame
    tf.clear() # clear existing
    
    for item in content_items:
        p = tf.add_paragraph()
        p.text = item
        p.level = 0
        for run in p.runs:
            run.font.name = 'Arial'
            run.font.size = Pt(24)

# Slide 1: Title Slide
slide_layout = prs.slide_layouts[0] # title layout
slide = prs.slides.add_slide(slide_layout)
title = slide.shapes.title
subtitle = slide.placeholders[1]

title.text = "Smart Budget Tracker\nAI-Assisted Personal Expense Management"
subtitle.text = "Name(s): Hashi Registration: XXXXXXXX\nDepartment of Computer Science, Semester 6\nInstitution Name\nDate: " + datetime.now().strftime("%Y-%m-%d")

for p in title.text_frame.paragraphs:
    for run in p.runs:
        run.font.name = 'Arial'
        run.font.size = Pt(40)
        run.font.bold = True

for p in subtitle.text_frame.paragraphs:
    for run in p.runs:
        run.font.name = 'Arial'
        run.font.size = Pt(24)

# Slide 2: Content
add_slide("Content", [
    "Introduction",
    "Background",
    "Functional Requirement",
    "Non-Functional Requirement",
    "System Design",
    "Implementation & Result",
    "Challenges and Limitations",
    "Future Scope",
    "Conclusion",
    "References"
])

# Slide 3: Introduction
add_slide("Introduction", [
    "Background: Personal finance tracking is tedious using manual spreadsheets.",
    "Problem Statement: Manual entry leads to error-prone expense tracking and poor financial habits. Apps lack automated paper-receipt automation.",
    "Objective: To develop an intelligent, mobile-first application using Optical Character Recognition (OCR) to automate tracking and provide real-time metrics."
])

# Slide 4: Functional Requirements
add_slide("Functional Requirements", [
    "Machine Learning OCR: Automatically extract total amounts and merchants from physical receipts via the camera.",
    "Categorization Engine: Organize expenses logically inside standard dynamic lists.",
    "Data Visualization: Provide interactive real-time spending charts.",
    "Secure Auth: End-to-end registered user profiles with isolated cloud structures."
])

# Slide 5: Non-Functional Requirements
add_slide("Non-Functional Requirements", [
    "Performance: OCR engine must parse strings under 3 seconds locally.",
    "Hardware/Software: Android 10+ or iOS 12+ device with physical camera access.",
    "Portability: Single Dart codebase strictly compiled for multiple mobile ecosystems.",
    "Reliability: Handle background operating-system memory limitations asynchronously."
])

# Slide 6: System Design
add_slide("System Design", [
    "Input Module: Flutter UI natively captures Camera output and credential forms.",
    "Processing Module: Google ML Kit locally processes arrays into logical text; Auth Service gateways secure access routes.",
    "Output Module: Firebase Cloud Firestore pushes persistent NoSQL state architecture back down to the UI charts."
])

# Slide 8: Implementation & Result
add_slide("Implementation & Result", [
    "Technologies Used: Dart runtime, Flutter Framework, Google ML Kit API, Firebase Cloud.",
    "Techniques: Regular Expression extraction processing, premium UI generation, NoSQL mapping.",
    "Result: Validated automated transaction entries via real-world printed camera snapshots."
])

# Slide 9: Challenges & Limitations
add_slide("Challenges & Limitations", [
    "Difficulties Faced: Overcoming hard native permissions natively on Android vs iOS, fixing RegEx mathematical constraints.",
    "Limitations: Highly faded receipts or complex font styles degrade accuracy.",
    "Limitations: Currently operates passively without direct Plaid Bank API hooks."
])

# Slide 10: Future Scope
add_slide("Future Scope", [
    "AI Recommendations: Integrating local LLMs to proactively advise on daily spending limits.",
    "Bank Integration: Syncing directly with bank portals via API for digital-only receipts.",
    "Multi-user synchronization: Real-time 'Household' expense sharing databases."
])

# Slide 11: Conclusion
add_slide("Conclusion", [
    "Summary: Deployed a scalable mobile tool that eradicates the friction of manual bookkeeping.",
    "Key Takeaways: OCR integration directly translates physical realities into actionable data metrics instantly."
])

# Slide 12: References
add_slide("References", [
    "[1] Google Developers, 'ML Kit Text Recognition API,' 2024. [Online].",
    "[2] Software Institute, 'Cross-Platform Strategies with SDKs,' IEEE, 2023.",
    "[3] Google Cloud, 'Firestore Database Schemas,' 2024. [Online]."
])

# Slide 13: Thank You
slide_layout = prs.slide_layouts[0] # similar to title
slide = prs.slides.add_slide(slide_layout)
title = slide.shapes.title
title.text = "Thank You!"
for p in title.text_frame.paragraphs:
    p.alignment = PP_ALIGN.CENTER
    for run in p.runs:
        run.font.name = 'Arial'
        run.font.size = Pt(60)
        run.font.bold = True

prs.save('Smart_Budget_Tracker_Presentation.pptx')
print("Successfully generated Smart_Budget_Tracker_Presentation.pptx")
