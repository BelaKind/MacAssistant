# Mac Assistant

A smarter alternative to Siri for your Mac: find any file instantly, organize your files and get tasks done. (work in progress) - This is my goal. Right now it's just a file browser.

## Screenshots

![demo](Screenshots/demo.png)

## Installation

To use this program you have to download it under the releases section.
Because this program is not signed by Apple you have to start it and then go into System Settings -> Privacy & Security and click on "Open Anyway".

## Requirements

- Mac with Apple silicon (M1 or newer)
- macOS 14 (Sonoma) or newer
- Spotlight indexing must be enabled, because the search uses `mdfind`. Files that are not indexed by Spotlight won't be found.

## How to use

You can type your search in the text field and also sort the results to find your files.

## Built with

This program uses the SwiftUI framework, so it is written in Swift with Xcode.

## New features & changes

- searching files and folders by typing their name in a text field
- a checkbox to only search in your home directory
- a dropdown menu to select a sorting option like 'newest', 'oldest', 'size' or 'A-Z'
- asynchronous code to prevent the program from freezing
- open files or folders directly or show them in Finder instead

## Coming soon

- support for menu bar access
- local LLM to handle tasks

## Side note

I'm building this program for the Terra event by Hack Club. This week was more about learning the new language and using Xcode. I will work on more complex functionality in the next weeks.