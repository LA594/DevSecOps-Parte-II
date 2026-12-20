pipeline {
    agent any

    stages {
        stage('Checkout') {
            steps {
                echo 'Aqui vamos buscar o código OG do linkding' //tivemos de apagar o repositório por causa do build anterior que já o tinha criado
                sh 'rm -rf linkding-src'
                sh 'git -c advice.detachedHead=false clone --depth 1 --branch v1.46.2 https://github.com/sissbruecker/linkding.git linkding-src'
            }
        }

        stage ('Criar o ambiente'){
            steps {
                sh 'mkdir -p reports'
                sh 'python3 -m venv venv'
            }
        }

        stage ('SAST::BAndit'){
            steps {
                sh '''. venv/bin/activate
                bandit -r linkding-src -f json -o reports/bandit.json --exit-zero'''

            }
        }

        stage ('SCA::Instalar'){
            steps{
                sh '''. venv/bin/activate
                uv export --directory linkding-src --format requirements.txt --no-hashes --no-emit-project > reports/requirements-linkding.txt
                pip-audit -r reports/requirements-linkding.txt --format json --output reports/pip-audit.json || true
                if [ ! -s reports/pip-audit.json ]; then
                echo "ERRO: ainda não há relatório pip-audit.json"
                exit 1
                fi'''
            }
        }

        stage ('Secret leaks::Gitleaks'){
            steps {
                sh 'gitleaks detect --source=linkding-src --no-git --config=configurar/gitleaks.toml --report-format=json --report-path=reports/gitleaks.json --exit-code 0'
            }
        }

        stage('Trivy'){
            steps{
                sh 'trivy fs --format json --output reports/trivy-fs.json --exit-code 0 linkding-src'
            }
        }

        stage ('Security Gate'){
            steps{
                sh 'bash regras_seguranca/security_gate.sh'
            }
        }

        stage ('Realização de testes'){
            steps {
                sh '''. venv/bin/activate
                mkdir -p linkding-src/data
                pip install -r reports/requirements-linkding.txt
                pip install pytest pytest-django 
                cd linkding-src
                pytest -n auto --tb=short -q --junitxml=../reports/junit.xml'''
            }
        }

   }

    post{
        always{
            archiveArtifacts artifacts: 'reports/*.json, reports/*.txt, reports/*.xml', allowEmptyArchive:true
            junit testResults: 'reports/junit.xml', allowEmptyResults:true
        }

        success {
            echo 'A pipeline passou, sem erros pelo Security Gate'
        }

        failure {
            echo 'A pipeline falhou. Se for preciso vê os relatórios que estão nos "Artifacts"'
        }
    }

}