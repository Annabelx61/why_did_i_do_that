# Why Did I Do That?

**Why Did I Do That?** is a personal self-reflection app designed to help people better understand their emotions, habits, and everyday behaviors. Users complete short check-ins about their mood, energy, stress, focus, and daily experiences. Over time, the app uses the saved entries, charts, and basic statistics to help users recognize patterns in their behavior and better understand what might be influencing them.

## Main Features

### 1. Home - Daily Check-ins

The Home page allows users to record how they are feeling and what might be affecting them throughout the day.

Each check-in includes:
- Mood, energy, stress, and focus ratings (1–5).
- Sleep, location, and who they are with.
- Possible triggers and personal responses.
- Hydration, exercise, and nutrition.
- An optional written reflection.

### 2. Stats

The Stats page takes the information from previous check-ins and turns it into visual summaries that make patterns easier to notice.

It includes:
- **Ratings over time:** Shows how mood, energy, stress, and focus change over time.
- **Habit comparisons:** Looks at how habits like sleep, exercise, hydration, and nutrition relate to personal ratings.
- **Trigger and response patterns:** Shows which responses are commonly associated with different triggers.
- **High-performance patterns:** Highlights habits and circumstances that appear more often on days with higher ratings and lower stress.

The goal is to help users notice possible relationships between their habits, experiences, and emotions. The statistics show associations, not proof that one thing causes another.

### 3. History

The History page allows users to look back at previous check-ins, review their answers, and revisit written reflections. This makes it easier to compare past experiences and see how things have changed over time.

### 4. Settings

Users can switch between light and dark mode and select a music preference for check-in time. Music playback is not yet implemented.

## Technology

The application is built using:
- **Flutter and Dart:** Used to develop the application and its interface.
- **Firebase Authentication:** Handles anonymous user sign-in.
- **Cloud Firestore:** Stores check-in entries in the cloud.
- **fl_chart:** Creates the charts and visualizations.

## Data and Statistics

Each check-in is saved as a document in Firebase. The app retrieves these entries and uses them to update the charts and statistics as more data is added.

For the statistical analysis, the app uses averages, frequency counts, and Pearson correlation. Some multiple-choice answers are converted into numerical scores so they can be compared with mood, energy, stress, and focus.

One important limitation is that correlation does not prove causation. The results are meant to help users reflect on their own experiences and recognize possible patterns, not make scientific or medical conclusions.

## Demo Data

The project includes sample check-ins to demonstrate how the charts and statistics work. These entries are only for demonstration purposes and do not represent actual user observations.
