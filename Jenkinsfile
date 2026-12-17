
pipeline {
    agent any

    environment {
        AWS_REGION = 'ap-south-1'
        ECR_REGISTRY = '710280692093.dkr.ecr.ap-south-1.amazonaws.com'
        ECR_REPOSITORY = 'habit-tracker'
        IMAGE_TAG = "${BUILD_NUMBER}"
    }

    tools {
        maven 'Maven'
    }

    stages {
        stage('Checkout') {
            steps {
                checkout scm
            }
        }

        stage('Build and Test') {
            steps {
                sh 'mvn clean verify'
            }
        }

        stage('SonarQube Analysis') {
            steps {
                withSonarQubeEnv('SonarQube') {
                    sh 'mvn sonar:sonar'
                }
            }
        }

        stage('Quality Gate') {
            steps {
                timeout(time: 5, unit: 'MINUTES') {
                    waitForQualityGate abortPipeline: true
                }
            }
        }

        stage('Docker Build') {
            steps {
                sh '''
                    docker build -t $ECR_REGISTRY/$ECR_REPOSITORY:$IMAGE_TAG .
                '''
            }
        }

        stage('Push to Amazon ECR') {
            steps {
                sh '''
                    aws ecr get-login-password --region $AWS_REGION | \
                    docker login --username AWS --password-stdin $ECR_REGISTRY

                    docker push $ECR_REGISTRY/$ECR_REPOSITORY:$IMAGE_TAG
                '''
            }
        }

        stage('Update Helm Image Tag in Git') {
            steps {
                withCredentials([usernamePassword(
                    credentialsId: 'github-credentials',
                    usernameVariable: 'GITHUB_USERNAME',
                    passwordVariable: 'GITHUB_TOKEN'
                )]) {
                    sh '''
                        set +x

                        sed -i "s/^  tag:.*/  tag: \\"${IMAGE_TAG}\\"/" \
                            helm/habit-tracker/values.yaml

                        git add helm/habit-tracker/values.yaml

                        if ! git diff --cached --quiet; then
                            git -c user.name="Jenkins" \
                                -c user.email="jenkins@localhost" \
                                commit -m "Update Habit Tracker image to ${IMAGE_TAG}"

                            ASKPASS=$(mktemp)
                            trap 'rm -f "$ASKPASS"' EXIT

                            cat > "$ASKPASS" <<'EOF'
#!/bin/sh
case "$1" in
    *Username*) printf '%s\n' "$GITHUB_USERNAME" ;;
    *Password*) printf '%s\n' "$GITHUB_TOKEN" ;;
esac
EOF

                            chmod 700 "$ASKPASS"

                            export GIT_ASKPASS="$ASKPASS"
                            export GIT_TERMINAL_PROMPT=0

                            git push origin HEAD:main
                        else
                            echo "Helm image tag has not changed."
                        fi
                    '''
                }
            }
        }
    }
}
