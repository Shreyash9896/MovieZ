# 🎬 MovieZ

A modern Flutter movie discovery application built using **Provider**, **Firebase Authentication**, and the **OMDb API**. Browse trending movies, search by title, view detailed movie information, and maintain your own personalized watchlist and favorites.

---

## 📱 Screenshots

| Login 
![Login](assets/screenshots/Login.png)

| Signup
![Signup](assets/screenshots/Signup.png)

| Home       
![Home](assets/screenshots/Home.png)

| Movie Details    
![Movie_Details](assets/screenshots/Movie_Details.png)

| Search  
![Search](assets/screenshots/Search.png)

| Favorites 
![Favorites](assets/screenshots/Favorites.png)

| Watchlist 
![Watchlist](assets/screenshots/Watchlist.png)

| Profile 
![You](assets/screenshots/You.png)


---

# ✨ Features

* 🔐 Firebase Email & Password Authentication
* 🎥 Browse popular and trending movies
* 🔎 Search movies by title
* ⭐ View IMDb ratings and movie details
* ❤️ Add movies to Favorites
* 📺 Create a personal Watchlist
* 🌙 Dark & Light Theme Support
* 📱 Responsive Material 3 UI
* ⚡ Provider State Management
* 🔄 Pull-to-refresh support
* 🎨 Smooth animations and reusable widgets

---

# 🛠️ Tech Stack

### Framework

* Flutter
* Dart

### State Management

* Provider

### Backend

* Firebase Authentication

### API

* OMDb API

### Local Storage

* SharedPreferences

### Architecture

* Feature-based Folder Structure
* MVC-inspired architecture
* ChangeNotifier Controllers

---

# 📂 Project Structure

```text
lib/
│
├── core/
│   ├── constants/
│   ├── theme/
│   ├── widgets/
│   └── utils/
│
├── features/
│   ├── auth/
│   ├── home/
│   ├── search/
│   ├── favorites/
│   ├── watchlist/
│   └── movie_details/
│
├── models/
│
├── services/
│
├── controllers/
│
└── main.dart
```

---

# 🚀 Getting Started

## 1. Clone the repository

```bash
git clone https://github.com/Shreyash9896/moviez.git
```

## 2. Open the project

```bash
cd moviez
```

## 3. Install dependencies

```bash
flutter pub get
```

## 4. Configure Firebase

Create a Firebase project and add:

* Android App
* google-services.json

Enable

* Firebase Authentication
* Email/Password Sign In

---

## 5. Configure OMDb API

Get your free API key from:

https://www.omdbapi.com/apikey.aspx

Replace your API key inside the API service.

Example:

```dart
const apiKey = "YOUR_API_KEY";
```

---

## 6. Run the app

```bash
flutter run
```

---

# 📦 Dependencies

Some of the major packages used:

```yaml
provider
firebase_core
firebase_auth
http
shared_preferences
cached_network_image
```

---

# 📖 What I Learned

This project helped me gain hands-on experience with:

* Flutter Architecture
* Provider State Management
* REST API Integration
* JSON Parsing
* Firebase Authentication
* Git & GitHub
* Reusable Widgets
* Theme Management
* Error Handling
* Responsive UI Design

---

# 🔮 Future Improvements

* Cloud Firestore Sync
* User Profiles
* Offline Movie Caching
* Movie Trailers
* Pagination
* Better Search Filters
* Unit & Widget Testing
* GitHub Actions CI/CD
* Push Notifications

---

# 👨‍💻 Author

**Shreyash Kamthe**

Flutter Developer

GitHub:
https://github.com/Shreyash9896

LinkedIn:
https://linkedin.com/in/Shreyash9896

---

# ⭐ Support

If you found this project helpful, consider giving it a ⭐ on GitHub.
