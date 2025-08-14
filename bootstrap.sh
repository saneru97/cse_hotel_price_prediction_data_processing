#!/bin/bash
# Bootstrap script for Political Sentiment Analysis EMR Cluster


echo " Installing sentiment analysis packages..."

# Update package manager
sudo yum update -y



echo "Installing visualization packages..."
sudo python3 -m pip install plotly seaborn matplotlib

echo "Installing NLP packages..."
sudo python3 -m pip install nltk textblob wordcloud

echo "Installing geographic analysis packages..."
sudo python3 -m pip install folium geopandas


echo "Installing additional utilities..."
sudo python3 -m pip install pandas numpy scikit-learn

# Download NLTK data
echo "Downloading NLTK data..."
python3 -c "import nltk; nltk.download('punkt'); nltk.download('stopwords'); nltk.download('wordnet')"

# Wait for JupyterHub to be installed and configured
echo "Waiting for JupyterHub installation..."
sleep 30

# Configure Jupyter - only on master node and only if JupyterHub is available
if [ -f /opt/aws/emr/instance-controller/lib/info/instance.json ]; then
    echo "Configuring Jupyter on master node..."
    
    # Check if jupyter command is available
    if command -v jupyter &> /dev/null; then
        # Generate config if it doesn't exist
        if [ ! -f ~/.jupyter/jupyter_notebook_config.py ]; then
            jupyter notebook --generate-config
        fi
        
        # Add configuration lines if they don't exist
        if ! grep -q "NotebookApp.ip = '0.0.0.0'" ~/.jupyter/jupyter_notebook_config.py; then
            echo "c.NotebookApp.ip = '0.0.0.0'" >> ~/.jupyter/jupyter_notebook_config.py
        fi
        if ! grep -q "NotebookApp.allow_root = True" ~/.jupyter/jupyter_notebook_config.py; then
            echo "c.NotebookApp.allow_root = True" >> ~/.jupyter/jupyter_notebook_config.py
        fi
        if ! grep -q "NotebookApp.open_browser = False" ~/.jupyter/jupyter_notebook_config.py; then
            echo "c.NotebookApp.open_browser = False" >> ~/.jupyter/jupyter_notebook_config.py
        fi
        echo "Jupyter configuration completed"
    else
        echo "Jupyter not yet available, skipping configuration"
    fi
else
    echo "Not on master node, skipping Jupyter configuration"
fi

# Create sample notebooks directory
mkdir -p /home/hadoop/notebooks


echo " Bootstrap script completed successfully!"
echo " Ready for political sentiment analysis!" 