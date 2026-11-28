pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
        timestamps()
        buildDiscarder(logRotator(numToKeepStr: '15'))
    }

    environment {
        APP_NAME        = 'project-devops'
        IMAGE_BASE      = 'project-devops-ci'
        IMAGE_TAG       = "${(env.TAG_NAME ?: (env.CHANGE_ID ? "pr-${env.CHANGE_ID}" : (env.BRANCH_NAME ?: 'local'))).replace('/', '-').toLowerCase()}-b${env.BUILD_NUMBER}"
        IMAGE_18        = "${IMAGE_BASE}:node18-${IMAGE_TAG}"
        IMAGE_20        = "${IMAGE_BASE}:node20-${IMAGE_TAG}"
        CONTAINER_NAME  = "project-devops-smoke-${env.BUILD_NUMBER}"
        GIT_BASH        = 'C:\\Program Files\\Git\\bin\\bash.exe'
        PATH+DOCKER_USR = "${env.LOCALAPPDATA ?: 'C:\\Users\\amirm\\AppData\\Local'}\\Programs\\DockerDesktop\\resources\\bin"
        PATH+DOCKER_SYS = 'C:\\Program Files\\Docker\\Docker\\resources\\bin'
    }

    stages {
        stage('Checkout') {
            steps {
                echo '=== [1/6] Checkout ==='
                checkout scm
            }
        }

        stage('Setup') {
            steps {
                echo '=== [2/6] Setup ==='
                script {
                    if (env.CHANGE_ID) {
                        env.PIPELINE_FLUX = "Flux 1 - Pull Request #${env.CHANGE_ID} -> ${env.CHANGE_TARGET}"
                    } else if (env.TAG_NAME) {
                        // Structure preparee pour Flux 3 : Build versionne sur tag vX.Y.Z
                        env.PIPELINE_FLUX = "Flux 3 - Release Tag ${env.TAG_NAME}"
                    } else if (env.BRANCH_NAME == 'dev') {
                        env.PIPELINE_FLUX = 'Flux 2 - Push/Merge sur dev'
                    } else {
                        env.PIPELINE_FLUX = "Branche ${env.BRANCH_NAME ?: 'unknown'}"
                    }
                    echo "Flux detecte : ${env.PIPELINE_FLUX}"
                }
                bat '''
                    @echo off
                    echo Checking environment tools... > setup.log
                    docker --version >> setup.log 2>&1 || exit /b 1
                    docker info --format "Docker Server Version: {{.ServerVersion}}" >> setup.log 2>&1 || exit /b 1
                    git --version >> setup.log 2>&1 || exit /b 1
                    if exist "%GIT_BASH%" (
                        "%GIT_BASH%" --version >> setup.log 2>&1
                    ) else (
                        echo WARNING: Git Bash not found at %GIT_BASH%, will try PATH bash >> setup.log
                    )
                    type setup.log
                '''
            }
        }

        stage('Build') {
            parallel {
                stage('Build Runtime 18') {
                    steps {
                        bat '''
                            @echo off
                            echo Building %IMAGE_18% with RUNTIME_VERSION=18...
                            docker build --build-arg RUNTIME_VERSION=18 -t %IMAGE_18% . > build_v18.log 2>&1
                            set BUILD_RC=%ERRORLEVEL%
                            type build_v18.log
                            exit /b %BUILD_RC%
                        '''
                    }
                }
                stage('Build Runtime 20') {
                    steps {
                        bat '''
                            @echo off
                            echo Building %IMAGE_20% with RUNTIME_VERSION=20...
                            docker build --build-arg RUNTIME_VERSION=20 -t %IMAGE_20% . > build_v20.log 2>&1
                            set BUILD_RC=%ERRORLEVEL%
                            type build_v20.log
                            exit /b %BUILD_RC%
                        '''
                    }
                }
            }
        }

        stage('Run (Docker)') {
            steps {
                echo '=== [4/6] Run (Docker) ==='
                script {
                    bat '''
                        @echo off
                        docker rm -f %CONTAINER_NAME% >nul 2>&1 || exit /b 0
                        docker run -d --name %CONTAINER_NAME% -p 127.0.0.1::3000 %IMAGE_20% > docker_run.log 2>&1
                        set RUN_RC=%ERRORLEVEL%
                        type docker_run.log
                        if not %RUN_RC%==0 exit /b %RUN_RC%
                        docker ps --filter "name=%CONTAINER_NAME%" >> docker_run.log 2>&1
                    '''
                    def portMapping = bat(
                        script: "@docker port ${env.CONTAINER_NAME} 3000/tcp",
                        returnStdout: true
                    ).trim()
                    def mappedPort = portMapping.tokenize(':').last().trim()
                    if (!mappedPort || !mappedPort.isInteger()) {
                        error("Impossible de determiner le port Docker mappe depuis: '${portMapping}'")
                    }
                    env.APP_URL = "http://127.0.0.1:${mappedPort}"
                    echo "Conteneur ${env.CONTAINER_NAME} demarre sur ${env.APP_URL}"
                }
            }
        }

        stage('Smoke Test') {
            steps {
                echo '=== [5/6] Smoke Test ==='
                bat '''
                    @echo off
                    set "BASH_EXE=bash"
                    if exist "%GIT_BASH%" set "BASH_EXE=%GIT_BASH%"
                    "%BASH_EXE%" -c "set -o pipefail; ./smoke_test.sh '%APP_URL%' 2>&1 | tee smoke_result.txt"
                '''
            }
        }

        stage('Archive Artifacts') {
            steps {
                echo '=== [6/6] Archive Artifacts ==='
                script {
                    def gitCommit = bat(script: '@git rev-parse --short HEAD', returnStdout: true).trim()
                    def reportContent = """========================================
JENKINS PIPELINE STATUS REPORT
========================================
Project       : ${env.APP_NAME}
Job Name      : ${env.JOB_NAME}
Build Number  : #${env.BUILD_NUMBER}
Flux          : ${env.PIPELINE_FLUX}
Branch / Tag  : ${env.TAG_NAME ?: env.BRANCH_NAME ?: 'N/A'}
Git Commit    : ${gitCommit}
Images Built  : ${env.IMAGE_18}, ${env.IMAGE_20}
Container     : ${env.CONTAINER_NAME}
App URL       : ${env.APP_URL}
Status        : SUCCESS (All 6 stages passed)
========================================
"""
                    writeFile file: 'pipeline_report.txt', text: reportContent
                    echo reportContent
                }
                archiveArtifacts artifacts: '*.txt, *.log', allowEmptyArchive: false, fingerprint: true
            }
        }
    }

    post {
        always {
            echo '=== [Cleanup] Arret et suppression conteneur/images temporaires ==='
            script {
                if (currentBuild.currentResult != 'SUCCESS') {
                    bat '''
                        @echo off
                        docker logs %CONTAINER_NAME% > container_failure.log 2>&1 || exit /b 0
                    '''
                    archiveArtifacts artifacts: '*.txt, *.log', allowEmptyArchive: true
                }
            }
            bat '''
                @echo off
                docker stop %CONTAINER_NAME% >nul 2>&1
                docker rm -f %CONTAINER_NAME% >nul 2>&1
                docker rmi -f %IMAGE_18% >nul 2>&1
                docker rmi -f %IMAGE_20% >nul 2>&1
                exit /b 0
            '''
        }
        success {
            echo "Pipeline termine avec succes (${env.PIPELINE_FLUX})."
        }
        failure {
            echo 'Pipeline en echec. Consultez les artefacts logs archives.'
        }
    }
}
