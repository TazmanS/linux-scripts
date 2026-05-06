#!/bin/bash

list_tasks() {
    echo "Scheduled tasks:"
    crontab -l 2> /dev/null || echo "No scheduled tasks found."
    echo
}

add_task() {
    read -p "Enter the command or script to be executed: " command
    read -p "Enter the schedule (hourly, daily, weekly): " schedule
    read -p "Enter any additional parameters: " parameters

    case $schedule in
        hourly)
            cron_schedule="0 * * * *"
            ;;
        daily)
            cron_schedule="0 0 * * *"
            ;;
        weekly)
            cron_schedule="0 0 * * 0"
            ;;
        *)
            echo "Invalid schedule. Please choose hourly, daily, or weekly."
            return
            ;;
    esac

    (
        crontab -l 2> /dev/null
        echo "$cron_schedule $command $parameters"
    ) | crontab -

    echo "Task scheduled successfully"
    echo
}

remove_task() {
    read -p "Enter the command or script to be removed: " command

    current_cron=$(crontab -l 2> /dev/null)
    if [ -z "$current_cron" ]; then
        echo "No scheduled tasks found."
        echo
        return
    fi

    updated_cron=$(printf '%s\n' "$current_cron" | grep -F -v -- "$command")
    printf '%s\n' "$updated_cron" | crontab -

    echo "Task removed successully."
    echo
}

while true; do
    echo "Task Scheduler"
    echo "1. List scheduled tasks"
    echo "2. Add a task"
    echo "3. Remove a task"
    echo "4. Exit"
    read -p "Enter your choice: " choice
    echo

    case $choice in
        1)
            list_tasks
            ;;
        2)
            add_task
            ;;
        3)
            remove_task
            ;;
        4)
            break
            ;;
        *)
            echo "Invalid choice. Please try again."
            echo
            ;;
    esac

done



