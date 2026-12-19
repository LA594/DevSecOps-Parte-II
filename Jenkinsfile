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
                uv export --directory linkding-src --format requirements.txt --no-hashes --no-emit-project > reports/requirements-linkding.txt || true
                pip-audit -r reports/requirements-linkding.txt --format json --output reports/pip-audit.json || true'''
            }
        }

        stage ('Secret leaks::Gitleaks'){
            steps {
                sh 'gitleaks detect --source=linkding-src --no-git --config=configurar/gitleaks.toml --report-format=json --report-path=reports/gitleaks.json || true'
            }
        }

        stage('Trivy'){
            steps{
                sh 'trivy fs --format json --output reports/trivy-fs.json linkding-src || true'
            }
        }

        stage ('Security Gate'){
            steps{
                sh 'bash scripts_seguranca/security_gate.sh'
            }
        }

        stage ('Realização de testes'){
            steps {
                sh '''. venv/bin/activate
                pip install pytest pytest-django || true
                cd linkding-src && pytest --tb=short -q || true'''
            }
        }

   }

    post{
        always{
            archiveArtifacts artifacts: 'reports/*.json, reports/*.txt', allowEmptyArchive:true
        }

        success {
            echo 'A pipeline passou, sem erros pelo Security Gate'
        }

        failure {
            echo 'A pipeline falhou. Se for preciso vê os relatórios que estão nos "Artifacts"'
        }
    }

}