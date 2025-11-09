# 📝 TaskFlow – Offline Task Management App

## 1. Project Description
**TaskFlow** is a modern offline-first task management application developed using **Flutter**, **Riverpod**, and **SQLite**.  
It allows users to create, organize, and manage multiple task lists efficiently, even without an internet connection.  
The app provides advanced features such as sorting, filtering, due date reminders, and a dark mode interface, ensuring a seamless user experience.

---

## 2. Tech Stack Used

| Layer | Technology / Library |
|--------|-----------------------|
| Framework | Flutter (Material 3) |
| Language | Dart |
| State Management | Riverpod |
| Database | SQLite (sqflite package) |
| Architecture | DAO + Repository + Notifier |
| Testing | Flutter Test, Golden Toolkit |
| UI Design | Material Design 3 |

---

## 3. Features

- ✅ Create, rename, and delete task lists
- ✅ Add, edit, and delete tasks within lists
- ✅ Assign priorities and due dates
- ✅ Filter tasks by status (To-do / In-progress / Done)
- ✅ Sort tasks by due date or priority
- ✅ “Due Soon” section (tasks due within 48 hours)
- ✅ Search tasks across all lists
- ✅ Dark mode toggle with theme persistence
- ✅ Offline support with SQLite local storage
- ✅ Smooth Material 3 UI animations

---

## 4. Architecture Overview

TaskFlow follows a **clean architecture** with distinct layers:

```
UI (Flutter Screens & Widgets)
   ↓
State Management (Riverpod Notifiers & Providers)
   ↓
Repository Layer (Abstraction of data logic)
   ↓
DAO Layer (SQLite CRUD operations)
   ↓
Local Database (sqflite)
```

This pattern ensures separation of concerns, maintainability, and scalability.

---

## 5. Folder Structure

```
lib/
 ├── data/
 │   ├── dao/              # SQLite DAOs
 │   ├── models/           # Data models (Task, TaskList)
 │   └── repository/       # Repositories connecting DAO & state
 ├── state/                # Riverpod providers & notifiers
 ├── ui/
 │   ├── screens/          # ListsScreen, TasksScreen, SearchScreen
 │   └── widgets/          # TaskCard, ListCard, etc.
 ├── main.dart             # Entry point
```

---

## 6. Installation & Run Instructions

1️⃣ Install **Flutter SDK (>=3.9.2)**  
2️⃣ Clone or copy the project:
```bash
git clone <your_repo_link>
cd task_management
```  
3️⃣ Get dependencies:
```bash
flutter pub get
```  
4️⃣ Run on emulator or device:
```bash
flutter run
```  
5️⃣ To build release APK:
```bash
flutter build apk --release
```

---

## 7. Tests Included

| Test Type | Description |
|------------|-------------|
| Repository Test | Ensures DAO and repository integration works |
| State Test | Verifies Riverpod state transitions |
| Widget Test | Validates task checkbox toggle behavior |
| Golden Test | Compares UI snapshots |
| Validation Test | Handles invalid task or empty input cases |

Run all tests:
```bash
flutter test
```  

---

## 8. Offline Mode Support

- Works **completely offline** using **SQLite local storage**
- No internet or backend connection required
- Data persists locally between app sessions

---

## 9. Author

**Mahadevaswamy H S**  
Department of MCA  
JSS Academy of Technical Education

---
