# Setup Guide

## Adding Swift Package Modules to Xcode

Since this project uses local Swift Package Manager modules, you need to add them to your Xcode project:

### Method 1: Via Xcode UI

1. Open `AssignmentProj.xcodeproj` in Xcode
2. Select the **AssignmentProj** project in the navigator (top item)
3. Select the **AssignmentProj** target
4. Go to the **"Package Dependencies"** tab
5. Click the **"+"** button at the bottom
6. Click **"Add Local..."**
7. Navigate to and add each module:
   - `Modules/Models`
   - `Modules/Networking`
   - `Modules/Persistence`
   - `Modules/Repository`
   - `Modules/UI`

8. For each package, make sure it's added to the target's dependencies:
   - Go to the **"General"** tab of the target
   - Under **"Frameworks, Libraries, and Embedded Content"**, ensure all packages are listed
   - If not, click **"+"** and add them

### Method 2: Via Project File (Advanced)

If you prefer to edit the project file directly, you can add package references manually. However, the UI method is recommended.

## Verifying Setup

After adding the packages:

1. Build the project (⌘B)
2. Check for any import errors
3. Run the app (⌘R)

## Troubleshooting

### "No such module" errors

- Make sure all packages are added to the target's dependencies
- Clean build folder (⌘ShiftK) and rebuild
- Restart Xcode

### Package resolution issues

- Make sure all Package.swift files are valid
- Check that package paths are correct
- Try removing and re-adding packages

### Build errors

- Ensure iOS deployment target is 17.0 or higher
- Check that all dependencies are properly linked
- Verify Swift version compatibility (5.9+)

