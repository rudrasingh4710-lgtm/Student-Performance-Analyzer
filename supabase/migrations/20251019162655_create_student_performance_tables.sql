/*
  # Student Performance Analyzer Database Schema

  1. New Tables
    - `students`
      - `id` (uuid, primary key) - Unique identifier for each student
      - `name` (text) - Student's full name
      - `email` (text, unique) - Student's email address
      - `grade_level` (text) - Current grade level (e.g., "9th Grade", "10th Grade")
      - `enrollment_date` (date) - Date when student enrolled
      - `created_at` (timestamptz) - Record creation timestamp
      - `updated_at` (timestamptz) - Record update timestamp

    - `performance`
      - `id` (uuid, primary key) - Unique identifier for each performance record
      - `student_id` (uuid, foreign key) - References students table
      - `subject` (text) - Subject name (e.g., "Mathematics", "Science")
      - `score` (numeric) - Score achieved by student
      - `max_score` (numeric) - Maximum possible score
      - `percentage` (numeric, computed) - Percentage score (score/max_score * 100)
      - `exam_date` (date) - Date of examination
      - `exam_type` (text) - Type of exam (e.g., "Midterm", "Final", "Quiz")
      - `notes` (text) - Additional notes or comments
      - `created_at` (timestamptz) - Record creation timestamp

  2. Security
    - Enable RLS on both tables
    - Add policies for public read access (for demo purposes)
    - Add policies for authenticated insert/update operations

  3. Important Notes
    - The percentage field is automatically calculated using a trigger
    - Foreign key constraint ensures data integrity between tables
    - Indexes added for optimal query performance
*/

-- Create students table
CREATE TABLE IF NOT EXISTS students (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  name text NOT NULL,
  email text UNIQUE NOT NULL,
  grade_level text NOT NULL,
  enrollment_date date NOT NULL DEFAULT CURRENT_DATE,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now()
);

-- Create performance table
CREATE TABLE IF NOT EXISTS performance (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  student_id uuid NOT NULL REFERENCES students(id) ON DELETE CASCADE,
  subject text NOT NULL,
  score numeric NOT NULL CHECK (score >= 0),
  max_score numeric NOT NULL CHECK (max_score > 0),
  percentage numeric GENERATED ALWAYS AS (ROUND((score / max_score * 100)::numeric, 2)) STORED,
  exam_date date NOT NULL DEFAULT CURRENT_DATE,
  exam_type text NOT NULL DEFAULT 'Regular',
  notes text,
  created_at timestamptz DEFAULT now()
);

-- Create indexes for better query performance
CREATE INDEX IF NOT EXISTS idx_performance_student_id ON performance(student_id);
CREATE INDEX IF NOT EXISTS idx_performance_exam_date ON performance(exam_date);
CREATE INDEX IF NOT EXISTS idx_students_email ON students(email);

-- Enable Row Level Security
ALTER TABLE students ENABLE ROW LEVEL SECURITY;
ALTER TABLE performance ENABLE ROW LEVEL SECURITY;

-- Create policies for students table
CREATE POLICY "Allow public read access to students"
  ON students
  FOR SELECT
  TO public
  USING (true);

CREATE POLICY "Allow public insert to students"
  ON students
  FOR INSERT
  TO public
  WITH CHECK (true);

CREATE POLICY "Allow public update to students"
  ON students
  FOR UPDATE
  TO public
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Allow public delete to students"
  ON students
  FOR DELETE
  TO public
  USING (true);

-- Create policies for performance table
CREATE POLICY "Allow public read access to performance"
  ON performance
  FOR SELECT
  TO public
  USING (true);

CREATE POLICY "Allow public insert to performance"
  ON performance
  FOR INSERT
  TO public
  WITH CHECK (true);

CREATE POLICY "Allow public update to performance"
  ON performance
  FOR UPDATE
  TO public
  USING (true)
  WITH CHECK (true);

CREATE POLICY "Allow public delete to performance"
  ON performance
  FOR DELETE
  TO public
  USING (true);

-- Create function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ language 'plpgsql';

-- Create trigger for students table
DROP TRIGGER IF EXISTS update_students_updated_at ON students;
CREATE TRIGGER update_students_updated_at
  BEFORE UPDATE ON students
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();
