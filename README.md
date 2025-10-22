# Student Performance Analyzer

A Python Flask web application for tracking and analyzing student academic performance with comprehensive analytics and visualizations.

## Features

- **Student Management**: Add, view, and manage student profiles
- **Performance Tracking**: Record student scores across multiple subjects and exam types
- **Visual Analytics**: Interactive charts and graphs for performance trends
- **Performance Metrics**: Automatic percentage calculation and grade distribution
- **Analytics Dashboard**: Comprehensive overview with subject-wise and student-wise comparisons

## Tech Stack

- **Backend**: Python Flask
- **Database**: Supabase (PostgreSQL)
- **Frontend**: HTML, CSS, JavaScript
- **Visualizations**: Chart.js

## Installation

1. Install Python dependencies:
```bash
pip install -r requirements.txt
```

2. Environment variables are already configured in `.env`

3. Database tables are already created in Supabase

## Running the Application

Start the Flask development server:
```bash
python app.py
```

The application will be available at `http://localhost:5000`

## Project Structure

```
├── app.py                 # Main Flask application
├── requirements.txt       # Python dependencies
├── templates/            # HTML templates
│   ├── base.html        # Base template
│   ├── index.html       # Home page
│   ├── students.html    # Students list
│   ├── student_detail.html  # Student detail with performance
│   ├── add_student.html     # Add student form
│   ├── add_performance.html # Add performance form
│   ├── analytics.html       # Analytics dashboard
│   └── error.html          # Error page
└── static/
    └── css/
        └── style.css    # Application styles
```

## Database Schema

### Students Table
- id (UUID, Primary Key)
- name (Text)
- email (Text, Unique)
- grade_level (Text)
- enrollment_date (Date)
- created_at, updated_at (Timestamps)

### Performance Table
- id (UUID, Primary Key)
- student_id (UUID, Foreign Key)
- subject (Text)
- score (Numeric)
- max_score (Numeric)
- percentage (Computed)
- exam_date (Date)
- exam_type (Text)
- notes (Text)
- created_at (Timestamp)

## Usage

1. **Add Students**: Navigate to "Add Student" to register new students
2. **Record Performance**: Click "Add Performance" on a student's detail page
3. **View Analytics**: Access the Analytics dashboard for comprehensive insights
4. **Track Progress**: View individual student performance trends with interactive charts
