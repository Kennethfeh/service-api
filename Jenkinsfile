@Library('platform') _

pipeline {
    agent { label 'linux && docker' }

    options {
        timestamps()
        ansiColor('xterm')
        timeout(time: 30, unit: 'MINUTES')
        buildDiscarder(logRotator(numToKeepStr: '20'))
    }

    stages {
        stage('Build') {
            steps {
                buildPython()
                script {
                    env.IMAGE = buildAndPushImage(ecrRepo: 'service-api')
                }
            }
        }
    }

    post {
        always {
            sh 'docker image prune -f || true'
            cleanWs()
        }
    }
}
