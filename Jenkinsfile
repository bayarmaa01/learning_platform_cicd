pipeline {
  agent any
  environment {
    IMAGE = "learning-app:${env.BUILD_NUMBER}"
    ECR_REPO = "<aws_account_id>.dkr.ecr.<region>.amazonaws.com/learning-app"
  }
  stages {
    stage('Checkout') {
      steps {
        checkout scm
      }
    }
    stage('Unit Tests') {
      steps {
        sh 'mvn -B test'
      }
    }
    stage('Build Jar') {
      steps {
        sh 'mvn -B -DskipTests package'
        sh 'ls -l target'
      }
    }
    stage('Build Docker Image') {
      steps {
        sh 'docker build -t ${IMAGE} .'
      }
    }
    stage('Scan Image (optional)') {
      steps {
        // call Snyk/Trivy/Sonar if configured
      }
    }
    stage('Push to ECR') {
      steps {
        // login to ECR and push
        sh '''
          aws ecr get-login-password --region <region> | docker login --username AWS --password-stdin ${ECR_REPO%/*}
          docker tag ${IMAGE} ${ECR_REPO}:${env.BUILD_NUMBER}
          docker push ${ECR_REPO}:${env.BUILD_NUMBER}
        '''
      }
    }
    stage('Deploy to Kubernetes') {
      steps {
        // use kubectl or helm to deploy. Example using helm upgrade --install:
        sh '''
          helm upgrade --install learning-app ./charts/learning-app \
            --set image.repository=${ECR_REPO} \
            --set image.tag=${BUILD_NUMBER} \
            --namespace production --create-namespace
        '''
      }
    }
    stage('Smoke Tests') {
      steps {
        // simple curl checks to service endpoint
        sh 'sleep 10'
        sh 'kubectl -n production get pods'
      }
    }
  }

  post {
    failure {
      echo "Build failed — trigger rollback (kubectl rollout undo)"
      sh 'kubectl -n production rollout undo deployment/learning-app'
    }
    success {
      echo "Deployed successfully: ${BUILD_NUMBER}"
    }
  }
}
