# Why Did I Do That?

**Why Did I Do That?** is a personal self-reflection app that helps users understand their emotions and daily behaviors. Users complete short check-ins about their mood, energy, stress, focus, and daily experiences. The app saves these entries and uses charts and basic statistics to help users recognize patterns over time.

## Main Features

### 1. Home - Daily Check-ins
Users record how they are feeling and what might be influencing them.

Check-ins include:
- Mood, energy, stress, and focus ratings (1–5).
- Sleep, location, and who they are with.
- Possible triggers and personal responses.
- Hydration, exercise, and nutrition.
- An optional written reflection.

### 2. Stats – Understanding Patterns
The Stats page turns saved check-ins into visual summaries.

It includes:
- **Ratings over time:** Tracks changes in mood, energy, stress, and focus.
- **Habit comparisons:** Explores relationships between sleep, exercise, hydration, nutrition, and personal ratings.
- **Trigger and response patterns:** Shows which responses are commonly associated with different triggers.
- **High-performance patterns:** Highlights habits and circumstances that appear frequently on days with higher ratings and lower stress.

The app uses descriptive statistics and correlation to explore relationships. These results show associations, not proof that one factor causes another.

### 3. History – Reviewing Check-ins
Users can view previous check-ins, review their answers, and revisit their written reflections.

### 4. Settings – Personalization
Users can switch between light and dark mode and select a music preference for check-in time. Music playback is not yet implemented.

## Technology

The application is built with:
- **Flutter and Dart:** Application development and interface.
- **Firebase Authentication:** Anonymous sign-in.
- **Cloud Firestore:** Cloud storage for check-ins.
- **fl_chart:** Charts and data visualization.

## Data and Statistics

Each check-in is saved as a document in Firebase. The app retrieves saved entries and updates its visualizations as new data is added.

For statistical analysis, the app uses averages, frequency counts, and Pearson correlation. Some multiple-choice answers are converted into numerical scores so they can be compared with mood, energy, stress, and focus.

**An important limitation:** Correlation does not establish causation. The results are intended to support personal reflection rather than make scientific or medical conclusions.

## Current Limitations

- Check-ins are not yet separated by individual user.
- Users cannot edit or delete saved entries within the app.
- Session tracking is currently limited to morning check-ins.
- Settings do not persist after restarting the app.
- Music playback has not been implemented.
- Statistical results become more meaningful as more check-in data is collected.

## Demo Data

The project includes optional sample check-ins to demonstrate how the charts and statistics work. These records are intended for demonstrations and are not actual user observations. 