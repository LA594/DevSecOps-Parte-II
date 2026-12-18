pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                echo 'Aqui vamos buscar o código OG do linkding'
                sh 'git clone --depth 1 --branch v1.46.2 https://github.com/sissbruecker/linkding.git linkding-src || true'
            }
        }

        stage ('Criar o ambiente'){
            steps {
                sh 'mkdir -p reports'
                sh 'python3 -m venv venv || true'
                sh '. venv/bin/activate && pip install -r linkding-src/requirenments.txt || true'
            }
        }

        satge ('SAST::BAndit'){
            steps {
                sh '''. venv/bin/activate || true
                bandit -r linkding-src \
                    -f json \
                    -o reports/bandit.json \
                    --exit-zero || true'''

            }
        }
    }

    post{
        always{
            archiveArtifacts artifacts: 'reports/*.json', allowEmptyArchive:true
        }
    }

}