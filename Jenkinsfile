pipeline {
    agent any

    parameters {
        booleanParam(
            name: 'AUTO_APPROVE_PROD',
            defaultValue: false,
            description: 'Set true to skip the manual approval prompt before PROD deployment'
        )
    }

    options {
        timestamps()
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    environment {
        APP_NAME = 'spring-jenkins-demo'
    }

    stages {
        stage('Environment Check') {
            steps {
                echo "Building ${env.APP_NAME} | Build #${env.BUILD_NUMBER} | Branch: ${env.GIT_BRANCH ?: 'main'}"
                sh '''
                    java -version
                    chmod +x mvnw scripts/deploy-and-verify.sh
                '''
            }
        }

        stage('Build') {
            steps {
                sh './mvnw -B clean compile'
            }
        }

        stage('Test') {
            steps {
                sh './mvnw -B test'
            }
            post {
                always {
                    junit allowEmptyResults: false, testResults: 'target/surefire-reports/*.xml'
                }
            }
        }

        stage('Package') {
            steps {
                sh './mvnw -B package -DskipTests'
                archiveArtifacts artifacts: 'target/*.jar', fingerprint: true
            }
        }

        stage('Deploy to DEV') {
            steps {
                sh './scripts/deploy-and-verify.sh dev 8081'
            }
        }

        stage('Deploy to QA') {
            steps {
                sh './scripts/deploy-and-verify.sh qa 8082'
            }
        }

        stage('Approve PROD') {
            when {
                expression { return !params.AUTO_APPROVE_PROD }
            }
            steps {
                timeout(time: 15, unit: 'MINUTES') {
                    input message: 'QA verification passed. Promote this build to PROD?', ok: 'Deploy to PROD'
                }
            }
        }

        stage('Deploy to PROD') {
            steps {
                sh './scripts/deploy-and-verify.sh prod 8083'
            }
        }
    }

    post {
        success {
            echo "Pipeline SUCCEEDED: ${env.APP_NAME} #${env.BUILD_NUMBER} passed DEV -> QA -> PROD!"
        }
        failure {
            echo "Pipeline FAILED at build #${env.BUILD_NUMBER}. Check Console Output and Test Results."
        }
        always {
            echo 'Build finished.'
        }
    }
}
