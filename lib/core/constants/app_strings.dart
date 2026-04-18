class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'KMU Practicals';
  static const String appTagline = 'Digital Practical Notebook System';
  static const String universityName = 'Khyber Medical University';
  static const String universityShort = 'KMU';

  // Auth
  static const String login = 'Sign In';
  static const String register = 'Create Account';
  static const String email = 'Email Address';
  static const String password = 'Password';
  static const String confirmPassword = 'Confirm Password';
  static const String fullName = 'Full Name';
  static const String rollNumber = 'Roll Number';
  static const String department = 'Department';
  static const String year = 'Academic Year';
  static const String selectRole = 'Select Your Role';
  static const String student = 'Student';
  static const String teacher = 'Faculty';
  static const String forgotPassword = 'Forgot Password?';
  static const String alreadyHaveAccount = 'Already have an account? Sign In';
  static const String dontHaveAccount = "Don't have an account? Sign Up";

  // Roles
  static const String roleStudent = 'student';
  static const String roleTeacher = 'teacher';

  // Subjects
  static const String anatomy = 'Anatomy';
  static const String physiology = 'Physiology';
  static const String microbiology = 'Microbiology';

  // Navigation
  static const String home = 'Home';
  static const String notebooks = 'Notebooks';
  static const String templates = 'Templates';
  static const String submissions = 'Submissions';
  static const String dashboard = 'Dashboard';
  static const String profile = 'Profile';

  // Notebook
  static const String newPractical = 'New Practical';
  static const String myNotebooks = 'My Notebooks';
  static const String draft = 'Draft';
  static const String submitted = 'Submitted';
  static const String graded = 'Graded';
  static const String aim = 'Aim';
  static const String procedure = 'Procedure';
  static const String observations = 'Observations';
  static const String diagram = 'Diagram';
  static const String vivaQuestions = 'Viva Questions';
  static const String conclusion = 'Conclusion';

  // Canvas
  static const String drawingCanvas = 'Drawing Canvas';
  static const String chooseTemplate = 'Choose Template';
  static const String clearCanvas = 'Clear Canvas';
  static const String saveDrawing = 'Save Drawing';

  // Errors
  static const String serverError = 'Server error occurred. Please try again.';
  static const String networkError = 'No internet connection. Working offline.';
  static const String authError = 'Authentication failed. Check credentials.';
  static const String unknownError = 'An unexpected error occurred.';
  static const String fieldRequired = 'This field is required.';
  static const String invalidEmail = 'Enter a valid email address.';
  static const String passwordTooShort = 'Password must be at least 8 characters.';
  static const String passwordMismatch = 'Passwords do not match.';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String notebooksCollection = 'notebooks';
  static const String submissionsCollection = 'submissions';
  static const String templatesCollection = 'templates';
  static const String feedbackCollection = 'feedback';
}
