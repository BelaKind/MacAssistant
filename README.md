# Mac Assistant

A smarter alternative to Siri for your Mac: find any file instantly, organize your files and get tasks done. (work in progress) - This is my goal. Right now it's just a file browser.

## Screenshots

![demo](Screenshots/Screenshot_mac_assistant.png)

## Installation

To use this program you have to download it under the releases section.
Because this program is not signed by Apple you have to start it and then go into System Settings -> Privacy & Security and click on "Open Anyway". After installation the App doesn't appear in the dock, instead search for a magnifiyng glas in the menubar.
When you first time search something macOS asks your for permission for secured folders. Click allow or the app can't find files in these folders.

## Requirements

- Mac with Apple silicon (M1 or newer)
- macOS 14 (Sonoma) or newer
- Spotlight indexing must be enabled, because the search uses `mdfind`. Files that are not indexed by Spotlight won't be found.

## How to use

You can type your search in the text field and also sort the results to find your files. **New:** You can select filter options or the number of shown results in dropdown menus.

Click on the file name to open the file with it's standard programm or click 'open in Finder' to ... open the file in Finder.

## Built with

This program uses the SwiftUI framework, so it is written in Swift with Xcode.

## New features & changes

- The app is now only in the menu bar and also hidden from the dock and app Switcher
 - There are new buttons to close the app window and to quit the app
- When the window loses focus it closes - I had the problem where it didn't close when I opened spotlight but it does now

- I added a filter for images, folders, files and apps
 - When you choose the image or apps filter it searches all matching files without the need to type something
 - You can choose if you want to display 50, 100, 200, 300 or 400 results
 - I Added a Z-A sorting option
 - removed search button because the app always searches automatically anyways

 - The infos under the path name now actually match the selected sorting option (creation date, modify date, size) and date and file size is formatted to made reading easier
 - I added a funtion that calculates the size of folders and thus of apps too
 - The shown lenght of a path is now max one line
  - Your can see the full path when you hover over it
- When nothing was found there's a text for that instead of showing 0 of 0

- I fixed a bug where you couldn't find files from secured folders (Desktop, Documents, Downloads) now the code triggers the macOS folder permission prompt


## Coming soon

- hotkey to start the app
- local LLM to handle tasks

## Side note

I'm building this program for the Terra event by Hack Club. In this and the last week I concentrated my work on the simple file browser now it's time to add first functionality with a local AI. 
I'm not planning to add just a chatbot like window but I want to try to implement the AI so that it just helps there were you are currently working. So like auto completion or auto suggestion when typing search Inquiry.
