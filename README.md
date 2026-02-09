# NoteCluster

An iPadOS app that lets you take handwritten notes with Apple Pencil, recognizes your handwriting, and automatically clusters related notes into projects.

## Features

- **Apple Pencil Note-Taking** - Full PencilKit canvas with tool picker for drawing and writing
- **Handwriting Recognition** - On-device text recognition using the Vision framework
- **Auto-Clustering** - Groups related notes into projects using NaturalLanguage embeddings and keyword analysis
- **Project Management** - Organize notes into color-coded projects, add summaries, and manage assignments
- **Persistent Storage** - All notes and projects stored locally with SwiftData

## Architecture

- **SwiftUI** - Declarative UI with NavigationSplitView for iPad
- **PencilKit** - Apple Pencil drawing and handwriting input
- **Vision** - VNRecognizeTextRequest for accurate handwriting OCR
- **NaturalLanguage** - NLEmbedding word vectors + NLTagger keyword extraction for clustering
- **SwiftData** - Persistence layer with Note and Project models

## Requirements

- iPadOS 17.0+
- Xcode 15.0+
- Apple Pencil (1st or 2nd generation)

## Project Structure

```
NoteCluster/
├── NoteClusterApp.swift          # App entry point with SwiftData container
├── ContentView.swift             # Main NavigationSplitView layout
├── Models/
│   ├── Note.swift                # Note model (drawing data, recognized text, keywords)
│   └── Project.swift             # Project model (name, color, keywords, notes)
├── Views/
│   ├── PencilCanvasView.swift    # UIViewRepresentable wrapper for PKCanvasView
│   ├── CanvasView.swift          # Drawing canvas with recognition controls
│   ├── NoteListView.swift        # Searchable list of all notes
│   ├── NoteDetailView.swift      # Note editing with title and canvas
│   ├── ProjectListView.swift     # Project list with auto-cluster button
│   └── ProjectDetailView.swift   # Project editor with note management
├── ViewModels/
│   ├── NotesViewModel.swift      # Note recognition and keyword extraction
│   └── ClusteringViewModel.swift # Orchestrates clustering workflow
└── Services/
    ├── HandwritingRecognizer.swift    # Vision-based handwriting OCR
    └── NoteClusteringService.swift   # NLP keyword extraction and agglomerative clustering
```
