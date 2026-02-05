pipeline {
    agent any

    stages {
        stage('Build and install dependencies') {
            steps {
                
                echo 'Building..'
                sh 'npm install'
                sh 'npm run build'
            }
        }
        stage('Test') {
            steps {
                echo 'Testing..'
                sh 'npm test'
            }
        }
        stage('build docker image') {

            steps {
                echo 'building docker image.'
                sh 'docker build -t my-app:latest .'
                
            }
        }
    }
}