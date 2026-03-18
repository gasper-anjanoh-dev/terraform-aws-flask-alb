from flask import Flask, jsonify
import socket

app = Flask(__name__)

@app.route('/')
def home():
    hostname = socket.gethostname()
    return f"""
    <html>
        <head><title>Terraform EC2 Demo</title></head>
        <body style="font-family: Arial; padding: 50px; background-color: #f0f0f0;">
            <h1 style="color: #232F3E;">�� Welcome to Gasper's Terraform Project!</h1>
            <h2>EC2 Instance Details:</h2>
            <ul>
                <li><strong>Hostname:</strong> {hostname}</li>
                <li><strong>Status:</strong> Running</li>
                <li><strong>Deployed via:</strong> Terraform Provisioners</li>
            </ul>
            <p style="color: green;">✅ Your infrastructure is working correctly!</p>
        </body>
    </html>
    """

@app.route('/health')
def health():
    return jsonify({"status": "healthy", "service": "terraform-demo"})

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=80)
