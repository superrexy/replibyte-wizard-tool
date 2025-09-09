# Replibyte Database Tools

Interactive bash script to simplify [Replibyte](https://github.com/Qovery/replibyte) database backup and restore operations.

## Prerequisites

- **Replibyte** must be installed on your system
  - Visit: https://github.com/Qovery/replibyte
- **Configuration file** (`conf.yaml`) must be present in the project directory

## Quick Start

1. Make the script executable:

   ```bash
   chmod +x replibyte-manager.sh
   ```

2. Run the script:
   ```bash
   ./replibyte-manager.sh
   ```

## Features

The script provides an interactive menu with the following options:

### 1. Setup Configuration

- Edit encryption key
- Update source database connection URI
- Update destination database connection URI
- View current configuration before making changes

### 2. Backup Database

- Creates database dumps using replibyte
- Automatically creates `dumps/` directory if needed
- Shows available backups after successful creation

### 3. Restore Database

- Lists all available backup files
- Option to restore from specific backup
- Option to restore from latest backup
- Interactive selection with numbered options

### 4. View Current Configuration

- Displays the current `conf.yaml` file contents
- Helpful for verifying settings before operations

### 5. Exit

- Clean exit from the application

## Configuration File Structure

The script expects a `conf.yaml` file with the following structure:

```yaml
encryption_key: your_encryption_key_here

source:
  connection_uri: "your_source_database_uri"

destination:
  connection_uri: "your_destination_database_uri"
```

## Directory Structure

```
project/
├── replibyte-manager.sh    # Main script
├── conf.yaml              # Configuration file
└── dumps/                 # Created automatically for backups
    └── dump-*/
        └── *.dump
```

## Usage Examples

### Basic Usage

```bash
./replibyte-manager.sh
# Follow the interactive menu prompts
```

### Configuration Setup

1. Select option `1` from main menu
2. Choose what to update (encryption key, source URI, or destination URI)
3. Enter new values when prompted
4. Return to main menu to proceed with backup/restore

### Creating Backups

1. Select option `2` from main menu
2. Script will automatically run: `replibyte -c conf.yaml dump create`
3. Check the `dumps/` directory for created backup files

### Restoring from Backups

1. Select option `3` from main menu
2. Choose from available backup files or select "latest"
3. Script will run the appropriate restore command

## Error Handling

The script includes validation for:

- Replibyte installation check
- Configuration file existence
- Empty input validation
- Invalid menu selections

## Compatibility

- **macOS**: Full support with BSD sed
- **Linux**: Full support with GNU sed
- **Shell**: Bash required

## Troubleshooting

### "replibyte not found" error

- Install replibyte following the official documentation
- Ensure replibyte is in your system PATH

### "Configuration file not found" error

- Create a `conf.yaml` file in the same directory as the script
- Use the configuration setup menu to populate values

### "No backup files found" error

- Create a backup first using option 2
- Check that the `dumps/` directory contains `.dump` files
