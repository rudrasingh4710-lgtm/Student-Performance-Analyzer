from flask import Flask, render_template, request, jsonify, redirect, url_for
from supabase import create_client
from dotenv import load_dotenv
import os

load_dotenv()

app = Flask(__name__)

supabase = create_client(
    os.getenv('VITE_SUPABASE_URL'),
    os.getenv('VITE_SUPABASE_ANON_KEY')
)

@app.route('/')
def index():
    return render_template('index.html')

@app.route('/students')
def students():
    try:
        response = supabase.table('students').select('*').order('created_at', desc=True).execute()
        return render_template('students.html', students=response.data)
    except Exception as e:
        return render_template('students.html', students=[], error=str(e))

@app.route('/student/<student_id>')
def student_detail(student_id):
    try:
        student = supabase.table('students').select('*').eq('id', student_id).single().execute()
        performance = supabase.table('performance').select('*').eq('student_id', student_id).order('created_at', desc=True).execute()
        return render_template('student_detail.html', student=student.data, performance=performance.data)
    except Exception as e:
        return render_template('error.html', error=str(e))

@app.route('/add-student', methods=['GET', 'POST'])
def add_student():
    if request.method == 'POST':
        try:
            data = {
                'name': request.form.get('name'),
                'email': request.form.get('email'),
                'grade_level': request.form.get('grade_level'),
                'enrollment_date': request.form.get('enrollment_date')
            }
            supabase.table('students').insert(data).execute()
            return redirect(url_for('students'))
        except Exception as e:
            return render_template('add_student.html', error=str(e))
    return render_template('add_student.html')

@app.route('/add-performance/<student_id>', methods=['GET', 'POST'])
def add_performance(student_id):
    if request.method == 'POST':
        try:
            data = {
                'student_id': student_id,
                'subject': request.form.get('subject'),
                'score': float(request.form.get('score')),
                'max_score': float(request.form.get('max_score')),
                'exam_date': request.form.get('exam_date'),
                'exam_type': request.form.get('exam_type'),
                'notes': request.form.get('notes')
            }
            supabase.table('performance').insert(data).execute()
            return redirect(url_for('student_detail', student_id=student_id))
        except Exception as e:
            student = supabase.table('students').select('*').eq('id', student_id).single().execute()
            return render_template('add_performance.html', student=student.data, error=str(e))

    student = supabase.table('students').select('*').eq('id', student_id).single().execute()
    return render_template('add_performance.html', student=student.data)

@app.route('/analytics')
def analytics():
    try:
        students = supabase.table('students').select('*').execute()
        performance = supabase.table('performance').select('*').execute()

        analytics_data = {
            'total_students': len(students.data),
            'total_assessments': len(performance.data),
            'students': students.data,
            'performance': performance.data
        }

        return render_template('analytics.html', data=analytics_data)
    except Exception as e:
        return render_template('analytics.html', data={}, error=str(e))

@app.route('/api/student-performance/<student_id>')
def api_student_performance(student_id):
    try:
        performance = supabase.table('performance').select('*').eq('student_id', student_id).order('exam_date').execute()
        return jsonify(performance.data)
    except Exception as e:
        return jsonify({'error': str(e)}), 500

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)
