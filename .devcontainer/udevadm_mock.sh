#!/bin/bash
# This script mocks the "udevadm info -e" command needed by the ESP-IDF vscode extension to discover the port automatically
# without the need of installing udev in the container (which does not make much sense tbh...)

if [ "$1" = "info" ] && [ "$2" = "-e" ]; then
    # Look into sysfs for any tty device attached to a USB bus
    for dev in /sys/class/tty/ttyUSB* /sys/class/tty/ttyACM*; do
        # Skip if no devices found
        [ -e "$dev" ] || continue
        
        # Get the internal kernel name
        node_name=$(basename "$dev")

        # Extract info from the parent USB device in sysfs
        usb_parent="$dev/device/../.."

        if [ -d "$usb_parent" ]; then
            vendor_id=$(cat "$usb_parent/idVendor" 2>/dev/null || echo "0000")
            model_id=$(cat "$usb_parent/idProduct" 2>/dev/null || echo "0000")
            mfr=$(cat "$usb_parent/manufacturer" 2>/dev/null || echo "Unknown")
        else
            vendor_id="0000"
            model_id="0000"
            mfr="Unknown"
        fi

        echo "P: $dev"
        echo "N: $node_name"
        echo "E: DEVNAME=/dev/$node_name"
        echo "E: SUBSYSTEM=tty"
        echo "E: ID_BUS=usb"
        echo "E: ID_VENDOR_ID=$vendor_id"
        echo "E: ID_MODEL_ID=$model_id"
        echo "E: ID_VENDOR=$manufacturer"
        echo ""
    done
    exit 0
fi

# Otherwise just exit sucessfully to prevent crashes
exit 0