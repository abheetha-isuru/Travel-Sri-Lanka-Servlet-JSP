#!/bin/bash

# Travel Sri Lanka - Build and Deploy Script

echo "=== Travel Sri Lanka Build Script ==="

# Check if Maven is installed
if ! command -v mvn &> /dev/null; then
    echo "Maven is not installed. Please install Maven first."
    exit 1
fi

# Clean and build
echo "Building project..."
mvn clean package

if [ $? -eq 0 ]; then
    echo "Build successful!"
    
    # Check if target directory exists
    if [ -d "target" ]; then
        echo "WAR file created: target/travel-sri-lanka-final.war"
        
        # Copy to Tomcat if path is provided
        if [ ! -z "$1" ]; then
            TOMCAT_PATH=$1
            if [ -d "$TOMCAT_PATH/webapps" ]; then
                echo "Copying WAR to Tomcat: $TOMCAT_PATH/webapps/"
                cp target/travel-sri-lanka-final.war "$TOMCAT_PATH/webapps/"
                echo "Deployment complete!"
                echo "Access the application at: http://localhost:8083/travel-sri-lanka-final"
            else
                echo "Invalid Tomcat path: $TOMCAT_PATH"
            fi
        else
            echo "To deploy to Tomcat, run: ./build.sh /path/to/tomcat"
        fi
    else
        echo "Build failed - no target directory found"
    fi
else
    echo "Build failed!"
    exit 1
fi

echo "=== Build Complete ==="
