pipeline {
    agent any

    options {
        disableConcurrentBuilds()
        timestamps()
    }

    environment {
        PATH = "${WORKSPACE}/tools/node/bin:${env.PATH}"
        NODE_VERSION = "v22.16.0"
        AZURE_HOST = "azureuser@85.211.250.46"
        AZURE_SOURCE_DIR = "/opt/task-management-source"
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Source code is checked out from GitHub.'
                sh 'pwd && ls -la'
            }
        }

        stage('Setup Node.js') {
            steps {
                sh '''
                    set -eu

                    if [ ! -x "$WORKSPACE/tools/node/bin/node" ]; then
                        echo "Downloading Node.js..."

                        mkdir -p "$WORKSPACE/tools/node"

                        curl -fL \
                            https://nodejs.org/dist/v22.16.0/node-v22.16.0-linux-x64.tar.xz \
                            -o "$WORKSPACE/node.tar.xz"

                        tar -xJf "$WORKSPACE/node.tar.xz" \
                            --strip-components=1 \
                            -C "$WORKSPACE/tools/node"

                        rm "$WORKSPACE/node.tar.xz"
                    fi

                    node --version
                    npm --version
                '''
            }
        }

        stage('Install Backend Dependencies') {
            steps {
                dir('backend') {
                    sh 'npm ci'
                }
            }
        }

        stage('Backend Syntax Validation') {
            steps {
                dir('backend') {
                    sh '''
                        set -eu

                        echo "Checking backend JavaScript files..."

                        find . \
                            -path './node_modules' -prune -o \
                            -name '*.js' -type f -print0 |
                            xargs -0 -r -n1 node --check

                        echo "Backend syntax validation successful!"
                    '''
                }
            }
        }

        stage('Install Frontend Dependencies') {
            steps {
                dir('frontend') {
                    sh 'npm ci'
                }
            }
        }

        stage('Frontend Lint') {
            steps {
                dir('frontend') {
                    sh 'npm run lint'
                }
            }
        }

        stage('Frontend Build') {
            steps {
                dir('frontend') {
                    sh 'npm run build'
                }
            }
        }

        stage('Deploy to Azure') {
            steps {
                withCredentials([
                    file(
                        credentialsId: 'azure-vm-ssh-file',
                        variable: 'SSH_KEY'
                    ),
                    usernamePassword(
                        credentialsId: 'dockerhub-credentials',
                        usernameVariable: 'DOCKERHUB_USER',
                        passwordVariable: 'DOCKERHUB_TOKEN'
                    )
                ]) {
                    sh '''#!/bin/bash
                        set -euo pipefail
                        set +x

                        chmod 600 "$SSH_KEY"

                        IMAGE_TAG=$(git rev-parse --short=12 HEAD)

                        SSH_OPTIONS=(
                            -i "$SSH_KEY"
                            -o IdentitiesOnly=yes
                            -o StrictHostKeyChecking=accept-new
                        )

                        echo "======================================"
                        echo "Deploying commit: $IMAGE_TAG"
                        echo "======================================"

                        echo "Transferring application source to Azure..."

                        tar -czf - \
                            --exclude=node_modules \
                            --exclude=dist \
                            --exclude=.git \
                            --exclude='.env' \
                            --exclude='.env.*' \
                            --exclude='*.tfstate*' \
                            --exclude='*.tfvars' \
                            --exclude='*.tfplan' \
                            backend \
                            frontend \
                            docker-compose.prod.yml \
                            ansible/remote-deploy.sh |
                        ssh "${SSH_OPTIONS[@]}" \
                            "$AZURE_HOST" \
                            "mkdir -p '$AZURE_SOURCE_DIR' && tar -xzf - -C '$AZURE_SOURCE_DIR'"

                        echo "Making deployment script executable..."

                        ssh "${SSH_OPTIONS[@]}" \
                            "$AZURE_HOST" \
                            "chmod +x '$AZURE_SOURCE_DIR/ansible/remote-deploy.sh'"

                        cleanup() {
                            echo "Logging out from Docker Hub..."

                            ssh "${SSH_OPTIONS[@]}" \
                                "$AZURE_HOST" \
                                "sudo -n docker logout" \
                                >/dev/null 2>&1 || true
                        }

                        trap cleanup EXIT

                        echo "Authenticating Azure with Docker Hub..."

                        printf '%s' "$DOCKERHUB_TOKEN" |
                        ssh "${SSH_OPTIONS[@]}" \
                            "$AZURE_HOST" \
                            "sudo -n docker login --username '$DOCKERHUB_USER' --password-stdin"

                        BACKEND_IMAGE="fonsekatdf/task-management-backend"
                        FRONTEND_IMAGE="fonsekatdf/task-management-frontend"

                        echo "Building Docker images on Azure..."

                        ssh "${SSH_OPTIONS[@]}" "$AZURE_HOST" \
                            "cd '$AZURE_SOURCE_DIR' && sudo -n docker build -t $BACKEND_IMAGE:$IMAGE_TAG -t $BACKEND_IMAGE:latest ./backend && sudo -n docker build -t $FRONTEND_IMAGE:$IMAGE_TAG -t $FRONTEND_IMAGE:latest ./frontend"

                        echo "Pushing Docker images to Docker Hub..."

                        ssh "${SSH_OPTIONS[@]}" "$AZURE_HOST" \
                            "sudo -n docker push $BACKEND_IMAGE:$IMAGE_TAG && sudo -n docker push $BACKEND_IMAGE:latest && sudo -n docker push $FRONTEND_IMAGE:$IMAGE_TAG && sudo -n docker push $FRONTEND_IMAGE:latest"

                        echo "Starting remote deployment..."

                        ssh "${SSH_OPTIONS[@]}" \
                            "$AZURE_HOST" \
                            "sudo -n bash '$AZURE_SOURCE_DIR/ansible/remote-deploy.sh' '$IMAGE_TAG'"

                        echo "Azure deployment completed successfully!"
                    '''
                }
            }
        }
    }

    post {
        success {
            echo 'Task Management App CI/CD completed successfully!'
        }

        failure {
            echo 'Task Management App CI/CD failed. Check the console output.'
        }

        always {
            echo 'Jenkins pipeline execution finished.'
        }
    }
}
