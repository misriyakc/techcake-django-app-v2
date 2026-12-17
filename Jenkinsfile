pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Validate') {
            steps {
                sh 'python3 -m compileall -q .'
                sh 'docker --version'
            }
        }

        stage('Deployment Notice') {
            steps {
                echo 'Deployment is managed by the GitHub Actions CodeDeploy workflow. This legacy Jenkins pipeline intentionally does not deploy to AWS.'
            }
        }
    }
}
