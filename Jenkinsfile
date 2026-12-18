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
                sh 'python3 -m venv venv || true'
                //vou tirar esta linha para corrigir o erro do linkding-src não existir
               // sh '. venv/bin/activate && pip install -r linkding-src/requirements.txt || true'
            }
        }

        stage ('SAST::BAndit'){
            steps {
                sh '''. venv/bin/activate
                bandit -r linkding-src -f json -o reports/bandit.json --exit-zero'''

            }
        }

        //temporário para verificar
       // stage('Verificar estrutura') {
         //   steps {
     //   sh 'ls -la linkding-src/'
       // sh 'ls -la linkding-src/requirements/ || true'
    //        }
 //       }
   // }

    post{
        always{
            archiveArtifacts artifacts: 'reports/*.json', allowEmptyArchive:true
        }
    }

}