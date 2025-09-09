#!/bin/bash

# Replibyte Manager Script
# Interactive menu script to simplify replibyte usage

CONFIG_FILE="conf.yaml"
DUMPS_DIR="./dumps"

# Colors for better UX
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to display header
show_header() {
    clear
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE}    REPLIBYTE MANAGER v1.0      ${NC}"
    echo -e "${BLUE}================================${NC}"
    echo ""
}

# Function to display main menu
show_menu() {
    echo -e "${YELLOW}Please select an option:${NC}"
    echo "1. Setup Configuration (Edit conf.yaml)"
    echo "2. Backup Database (Create Dump)"
    echo "3. Restore Database (Restore from Dump)"
    echo "4. View Current Configuration"
    echo "5. Exit"
    echo ""
    echo -n "Enter your choice [1-5]: "
}

# Function to validate if replibyte is installed
check_replibyte() {
    if ! command -v replibyte &> /dev/null; then
        echo -e "${RED}Error: replibyte not found!${NC}"
        echo "Please install replibyte first."
        echo "Visit: https://github.com/Qovery/replibyte"
        exit 1
    fi
}

# Function to validate config file exists
check_config() {
    if [[ ! -f "$CONFIG_FILE" ]]; then
        echo -e "${RED}Error: File $CONFIG_FILE not found!${NC}"
        exit 1
    fi
}

# Function to setup configuration
setup_config() {
    show_header
    echo -e "${YELLOW}=== SETUP CONFIGURATION ===${NC}"
    echo ""

    check_config

    echo "Current configuration:"
    cat "$CONFIG_FILE"
    echo ""

    while true; do
        echo -e "${YELLOW}Select what to change:${NC}"
        echo "1. Encryption Key"
        echo "2. Source Connection URI"
        echo "3. Destination Connection URI"
        echo "4. Back to main menu"
        echo ""
        echo -n "Enter your choice [1-4]: "
        read -r setup_choice

        case $setup_choice in
            1)
                echo -n "Enter new encryption key: "
                read -r new_key
                if [[ -n "$new_key" ]]; then
                    # Use sed to replace encryption_key line
                    if [[ "$OSTYPE" == "darwin"* ]]; then
                        # macOS sed
                        sed -i '' "s/^encryption_key:.*/encryption_key: $new_key/" "$CONFIG_FILE"
                    else
                        # Linux sed
                        sed -i "s/^encryption_key:.*/encryption_key: $new_key/" "$CONFIG_FILE"
                    fi
                    echo -e "${GREEN}Encryption key successfully updated!${NC}"
                else
                    echo -e "${RED}Encryption key cannot be empty!${NC}"
                fi
                ;;
            2)
                echo -n "Enter new source connection URI: "
                read -r new_source
                if [[ -n "$new_source" ]]; then
                    # Replace source connection_uri
                    if [[ "$OSTYPE" == "darwin"* ]]; then
                        sed -i '' "/^source:/,/^[^ ]/ s|connection_uri:.*|  connection_uri: \"$new_source\"|" "$CONFIG_FILE"
                    else
                        sed -i "/^source:/,/^[^ ]/ s|connection_uri:.*|  connection_uri: \"$new_source\"|" "$CONFIG_FILE"
                    fi
                    echo -e "${GREEN}Source connection URI successfully updated!${NC}"
                else
                    echo -e "${RED}Source connection URI cannot be empty!${NC}"
                fi
                ;;
            3)
                echo -n "Enter new destination connection URI: "
                read -r new_dest
                if [[ -n "$new_dest" ]]; then
                    # Replace destination connection_uri
                    if [[ "$OSTYPE" == "darwin"* ]]; then
                        sed -i '' "/^destination:/,/^[^ ]/ s|connection_uri:.*|  connection_uri: $new_dest|" "$CONFIG_FILE"
                    else
                        sed -i "/^destination:/,/^[^ ]/ s|connection_uri:.*|  connection_uri: $new_dest|" "$CONFIG_FILE"
                    fi
                    echo -e "${GREEN}Destination connection URI successfully updated!${NC}"
                else
                    echo -e "${RED}Destination connection URI cannot be empty!${NC}"
                fi
                ;;
            4)
                return
                ;;
            *)
                echo -e "${RED}Invalid choice!${NC}"
                ;;
        esac

        if [[ $setup_choice != 4 ]]; then
            echo ""
            echo "Press Enter to continue..."
            read -r
        fi
    done
}

# Function to create backup
create_backup() {
    show_header
    echo -e "${YELLOW}=== CREATE BACKUP ===${NC}"
    echo ""

    check_config

    # Create dumps directory if it doesn't exist
    mkdir -p "$DUMPS_DIR"

    echo "Starting database backup process..."
    echo -e "${BLUE}Command: replibyte -c $CONFIG_FILE dump create${NC}"
    echo ""

    if replibyte -c "$CONFIG_FILE" dump create; then
        echo ""
        echo -e "${GREEN}Backup successfully created!${NC}"
        echo ""
        echo "Available backups:"
        if [[ -d "$DUMPS_DIR" ]]; then
            ls -la "$DUMPS_DIR"
        fi
    else
        echo -e "${RED}Backup failed! Please check configuration and database connection.${NC}"
    fi

    echo ""
    echo "Press Enter to return to main menu..."
    read -r
}

# Function to restore database
restore_database() {
    show_header
    echo -e "${YELLOW}=== RESTORE DATABASE ===${NC}"
    echo ""

    check_config

    # Check if dumps directory exists and has files
    if [[ ! -d "$DUMPS_DIR" ]]; then
        echo -e "${RED}Dumps folder not found!${NC}"
        echo "Please create a backup first."
        echo ""
        echo "Press Enter to return to main menu..."
        read -r
        return
    fi

    # List available dumps
    echo "Available backups:"
    dump_files=($(find "$DUMPS_DIR" -type f -name "*.dump" 2>/dev/null | sort))

    if [[ ${#dump_files[@]} -eq 0 ]]; then
        echo -e "${RED}No backup files found in dumps folder!${NC}"
        echo "Please create a backup first."
        echo ""
        echo "Press Enter to return to main menu..."
        read -r
        return
    fi

    # Show available dumps with numbers
    for i in "${!dump_files[@]}"; do
        echo "$((i+1)). $(basename "${dump_files[$i]}")"
    done
    echo "$((${#dump_files[@]}+1)). Restore latest dump"
    echo "$((${#dump_files[@]}+2)). Back to main menu"
    echo ""

    echo -n "Select backup to restore [1-$((${#dump_files[@]}+2))]: "
    read -r restore_choice

    if [[ "$restore_choice" == "$((${#dump_files[@]}+2))" ]]; then
        return
    elif [[ "$restore_choice" == "$((${#dump_files[@]}+1))" ]]; then
        # Restore latest
        echo ""
        echo "Starting restore with latest dump..."
        echo -e "${BLUE}Command: replibyte -c $CONFIG_FILE dump restore remote --value latest${NC}"
        echo ""

        if replibyte -c "$CONFIG_FILE" dump restore remote --value latest; then
            echo -e "${GREEN}Restore successful!${NC}"
        else
            echo -e "${RED}Restore failed! Please check configuration and database connection.${NC}"
        fi
    elif [[ "$restore_choice" =~ ^[0-9]+$ ]] && [[ "$restore_choice" -ge 1 ]] && [[ "$restore_choice" -le "${#dump_files[@]}" ]]; then
        # Restore specific dump
        selected_dump="${dump_files[$((restore_choice-1))]}"
        dump_name=$(basename "$selected_dump" .dump)

        echo ""
        echo "Starting restore with dump: $(basename "$selected_dump")"
        echo -e "${BLUE}Command: replibyte -c $CONFIG_FILE dump restore remote --value $dump_name${NC}"
        echo ""

        if replibyte -c "$CONFIG_FILE" dump restore remote --value "$dump_name"; then
            echo -e "${GREEN}Restore successful!${NC}"
        else
            echo -e "${RED}Restore failed! Please check configuration and database connection.${NC}"
        fi
    else
        echo -e "${RED}Invalid choice!${NC}"
    fi

    echo ""
    echo "Press Enter to return to main menu..."
    read -r
}

# Function to view current configuration
view_config() {
    show_header
    echo -e "${YELLOW}=== CURRENT CONFIGURATION ===${NC}"
    echo ""

    if [[ -f "$CONFIG_FILE" ]]; then
        echo -e "${BLUE}File: $CONFIG_FILE${NC}"
        echo "----------------------------------------"
        cat "$CONFIG_FILE"
        echo "----------------------------------------"
    else
        echo -e "${RED}Configuration file $CONFIG_FILE not found!${NC}"
    fi

    echo ""
    echo "Press Enter to return to main menu..."
    read -r
}

# Main function
main() {
    # Check if replibyte is installed
    check_replibyte

    while true; do
        show_header
        show_menu
        read -r choice

        case $choice in
            1)
                setup_config
                ;;
            2)
                create_backup
                ;;
            3)
                restore_database
                ;;
            4)
                view_config
                ;;
            5)
                echo -e "${GREEN}Thank you for using Replibyte Manager!${NC}"
                exit 0
                ;;
            *)
                echo -e "${RED}Invalid choice! Please select 1-5.${NC}"
                sleep 2
                ;;
        esac
    done
}

# Run main function
main "$@"
