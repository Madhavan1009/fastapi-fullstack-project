pipeline {
    agent any

    triggers {
        pollSCM('H/2 * * * *')
    }

    environment {
        IMAGE      = "madhavan011/hr-guardrails:build-${BUILD_NUMBER}"
        DOCKERHUB  = credentials('dockerhub')
        GCP_KEY    = credentials('gcp-key')
        PROJECT_ID = 'project-2ee080c3-7141-433e-b96'
    }

    stages {
        stage('Build') {
            steps {
                sh 'docker build -t $IMAGE .'
            }
        }

        stage('Test') {
            environment {
                CHECK = "import urllib.request; urllib.request.urlopen('http://localhost:8000/api/status')"
            }
            steps {
                sh '''
                    docker run -d --name hr-test-$BUILD_NUMBER -e OPENAI_API_KEY=sk-test-not-real $IMAGE
                    for i in $(seq 1 30); do
                        if docker exec hr-test-$BUILD_NUMBER python -c "$CHECK" 2>/dev/null; then
                            echo "App started inside the container"
                            exit 0
                        fi
                        echo "Waiting for the app to start..."
                        sleep 5
                    done
                    docker logs hr-test-$BUILD_NUMBER
                    exit 1
                '''
            }
            post {
                always {
                    sh 'docker rm -f hr-test-$BUILD_NUMBER || true'
                }
            }
        }

        stage('Push') {
            steps {
                sh 'echo $DOCKERHUB_PSW | docker login -u $DOCKERHUB_USR --password-stdin'
                retry(3) {
                    sh 'docker push $IMAGE'
                }
            }
            post {
                always {
                    sh 'docker logout'
                }
            }
        }

        stage('Deploy') {
            steps {
                sh '''
                    gcloud auth activate-service-account --key-file=$GCP_KEY
                    gcloud run deploy hr-guardrails \
                        --image asia-south1-docker.pkg.dev/$PROJECT_ID/dockerhub/$IMAGE \
                        --region asia-south1 --project $PROJECT_ID --quiet
                    gcloud run services update-traffic hr-guardrails --to-latest \
                        --region asia-south1 --project $PROJECT_ID --quiet
                '''
            }
        }
    }

    post {
        success {
            echo "Live on Cloud Run: ${IMAGE}"
        }
    }
}