pipeline {
    agent any

    stages {
        stage("Hello world") {
            steps {
                echo 'Pipeline DevSecOps — linkding v1.46.2'
                sh 'echo "Bandit: $(bandit --version)"'
                sh 'echo "Gitleaks: $(gitleaks version)"'
                sh 'echo "Trivy: $(trivy --version)"'
                sh 'echo "pip-audit: $(pip-audit --version)"'
                sh 'echo "docker.io: $(docker --version)"'
            }
        }
    }
    post {
        always {
            echo 'O Pipeline terminou!!'
        }
    }
}