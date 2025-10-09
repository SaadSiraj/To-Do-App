# Task Manager - Flutter Application

> **Private Project for GitHub** - This is a private repository for personal development and portfolio purposes.

A comprehensive task management Flutter application with beautiful UI, advanced features, and productivity analytics.

## 🚀 Features

### Core Functionality

- ✅ **Task Management**: Create, edit, delete, and organize tasks
- 📊 **Priority System**: 4-level priority system (Low, Medium, High, Urgent)
- 🏷️ **Categories**: Organize tasks by Work, Personal, Health, Education, Shopping, and Other
- 📅 **Due Dates**: Set due dates and times with overdue detection
- 🏷️ **Tags**: Add custom tags to tasks for better organization
- ⏱️ **Time Tracking**: Estimate and track actual time spent on tasks

### Advanced Features

- 🔍 **Smart Search**: Search tasks by title, description, or tags
- 🎯 **Filtering**: Filter by status, category, priority, and completion
- 📈 **Analytics**: Comprehensive statistics and productivity metrics
- 🎨 **Beautiful UI**: Modern Material Design 3 with smooth animations
- 💾 **Local Storage**: Persistent data storage with SharedPreferences
- 📱 **Responsive**: Optimized for mobile devices

### Task Status Management

- 📋 **Pending**: Newly created tasks
- ▶️ **In Progress**: Currently active tasks
- ✅ **Completed**: Finished tasks
- ❌ **Cancelled**: Cancelled tasks

### Analytics & Insights

- 📊 **Completion Rate**: Track your task completion percentage
- ⏰ **Productivity Score**: AI-powered productivity assessment
- 📈 **Trends**: Visual charts for priority and category distribution
- 🎯 **Performance Metrics**: Average completion time and efficiency ratios

## 🛠️ Technical Stack

- **Framework**: Flutter 3.7.2+
- **Language**: Dart
- **State Management**: StatefulWidget with setState
- **Local Storage**: SharedPreferences
- **UI**: Material Design 3
- **Architecture**: Clean Architecture with Service Layer

## 📱 Screenshots

### Main Features

- **Task List**: Beautiful card-based task display with priority indicators
- **Add Task**: Comprehensive task creation with all options
- **Task Details**: Detailed task view with full information
- **Statistics**: Analytics dashboard with charts and metrics
- **Filtering**: Advanced filtering and search capabilities

## 🚀 Getting Started

### Prerequisites

- Flutter SDK 3.7.2 or higher
- Dart SDK
- Android Studio / VS Code with Flutter extensions

### Installation

1. **Clone the repository**

   ```bash
   git clone <repository-url>
   cd task_manager
   ```

2. **Install dependencies**

   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

### Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  shared_preferences: ^2.2.2
  intl: ^0.19.0
```

## 📁 Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/
│   └── task.dart            # Task data model
├── services/
│   └── task_service.dart    # Task management service
├── screens/
│   ├── task_list_screen.dart    # Main task list
│   ├── add_task_screen.dart     # Create/edit tasks
│   ├── task_detail_screen.dart  # Task details view
│   └── task_statistics_screen.dart # Analytics dashboard
└── widgets/
    ├── task_card.dart           # Task display card
    ├── task_search_bar.dart    # Search functionality
    ├── task_filter_bottom_sheet.dart # Filtering options
    ├── statistics_card.dart    # Statistics display
    ├── priority_chart.dart     # Priority distribution chart
    ├── category_chart.dart     # Category distribution chart
    └── productivity_chart.dart # Productivity metrics
```

## 🎨 UI/UX Features

### Design System

- **Material Design 3**: Latest design guidelines
- **Color Scheme**: Blue-based color palette with semantic colors
- **Typography**: Consistent text styles and hierarchy
- **Spacing**: 8px grid system for consistent spacing
- **Animations**: Smooth transitions and micro-interactions

### User Experience

- **Intuitive Navigation**: Clear navigation patterns
- **Accessibility**: Screen reader support and semantic labels
- **Performance**: Optimized rendering and smooth scrolling
- **Responsive**: Adapts to different screen sizes

## 📊 Data Models

### Task Model

```dart
class Task {
  final String id;
  final String title;
  final String description;
  final TaskPriority priority;
  final TaskStatus status;
  final TaskCategory category;
  final DateTime createdAt;
  final DateTime? dueDate;
  final DateTime? completedAt;
  final List<String> tags;
  final int estimatedMinutes;
  final int actualMinutes;
}
```

### Enums

- **TaskPriority**: low, medium, high, urgent
- **TaskStatus**: pending, inProgress, completed, cancelled
- **TaskCategory**: work, personal, health, education, shopping, other

## 🔧 Service Layer

### TaskService

- **CRUD Operations**: Create, read, update, delete tasks
- **Filtering**: Advanced filtering capabilities
- **Search**: Text-based search functionality
- **Analytics**: Statistics and metrics calculation
- **Storage**: Persistent data management

## 🎯 Key Features Explained

### Task Management

- Create tasks with comprehensive details
- Set priorities and categories
- Add due dates and time estimates
- Tag tasks for better organization
- Track completion status

### Analytics Dashboard

- **Overview Cards**: Total, completed, in-progress, and overdue tasks
- **Completion Rate**: Visual progress indicator
- **Productivity Score**: AI-powered assessment
- **Charts**: Priority and category distribution
- **Metrics**: Average completion time and efficiency

### Search & Filter

- **Text Search**: Search by title, description, or tags
- **Status Filter**: Filter by task status
- **Category Filter**: Filter by task category
- **Priority Filter**: Filter by priority level
- **Date Filter**: Filter by due date ranges

## 🚀 Future Enhancements

### Planned Features

- 🔔 **Notifications**: Due date reminders and alerts
- 🌐 **Cloud Sync**: Cross-device synchronization
- 👥 **Collaboration**: Team task management
- 📊 **Advanced Analytics**: More detailed insights
- 🎨 **Themes**: Dark mode and custom themes
- 📱 **Widgets**: Home screen widgets
- 🔄 **Backup**: Data export and import

### Technical Improvements

- **State Management**: Riverpod or Bloc for better state management
- **Database**: SQLite for more complex queries
- **API Integration**: Backend synchronization
- **Testing**: Comprehensive unit and widget tests
- **CI/CD**: Automated build and deployment

## 🤝 Contributing

We welcome contributions! Please feel free to submit a Pull Request.

### Development Guidelines

- Follow Flutter/Dart style guidelines
- Write comprehensive tests
- Update documentation
- Ensure code quality with linting

## 📄 License

> **Private Project** - This is a private repository for personal development and portfolio purposes. Not intended for public distribution.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Material Design team for the design system
- Open source community for inspiration

## 📞 Support

If you have any questions or need help, please:

- Open an issue on GitHub
- Check the documentation
- Review the code examples

---

**Built with ❤️ using Flutter**
