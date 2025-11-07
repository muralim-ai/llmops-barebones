# 🎓 LLMOps Learning Project - RAG Chat Application

**Welcome, Future LLMOps Engineer!** This project teaches you CI/CD for AI applications through hands-on practice.

## 📚 What You'll Learn

1. **Infrastructure as Code (IaC)** - Define cloud resources using Bicep
2. **Containerization** - Package apps with Docker
3. **Orchestration** - Deploy at scale with Kubernetes (AKS)
4. **CI/CD** - Automate build, test, and deployment
5. **LLMOps** - Best practices for production AI systems

## 📂 Project Structure

```
LLMOps_Prep/
├── app/                    # Your FastAPI application
│   ├── main.py            # Simple RAG chat with WebSocket (92 lines)
│   ├── requirements.txt   # Python dependencies
│   └── Dockerfile         # Container definition
├── infra/                 # Azure infrastructure
│   ├── main.bicep         # Main deployment file
│   └── resources.bicep    # Resource definitions (ACR, AKS, OpenAI, VNet)
├── k8s/                   # Kubernetes configs
│   └── deployment.yaml    # Deployment + Service definition
└── .github/workflows/     # CI/CD pipeline
    └── deploy.yml         # Automated deployment workflow
```

## 🚀 Getting Started - Step by Step

### **Phase 1: Set Up Azure Infrastructure** (One-time setup)

1. **Login to Azure**
   ```bash
   az login
   ```

2. **Deploy Infrastructure** (Takes ~10 minutes)
   ```bash
   cd infra
   az deployment sub create \
     --location eastus \
     --template-file main.bicep \
     --parameters projectName=llmops$(Get-Random -Maximum 9999)
   ```
   
   This creates:
   - ✅ Resource Group
   - ✅ Azure Container Registry (ACR) - stores Docker images
   - ✅ Azure Kubernetes Service (AKS) - runs containers
   - ✅ Azure OpenAI - GPT-4o + embeddings
   - ✅ Virtual Network - private networking

3. **Save the output values** - you'll need them!

### **Phase 2: Test Locally** (Before cloud deployment)

1. **Run the app locally**
   ```bash
   cd app
   pip install -r requirements.txt
   uvicorn main:app --reload --port 8004
   ```

2. **Open browser**: http://localhost:8004
   - Type: "What is insurance?"
   - See the RAG pattern in action!

3. **Test Docker locally**
   ```bash
   docker build -t rag-chat:test .
   docker run -p 8004:8004 rag-chat:test
   ```

### **Phase 3: Set Up GitHub Actions** (One-time)

1. **Create Azure Service Principal**
   ```bash
   az ad sp create-for-rbac \
     --name "github-actions-llmops" \
     --role contributor \
     --scopes /subscriptions/{subscription-id}/resourceGroups/rg-llmops-learn \
     --sdk-auth
   ```

2. **Add to GitHub Secrets**
   - Go to GitHub repo → Settings → Secrets → New secret
   - Name: `AZURE_CREDENTIALS`
   - Value: Paste the entire JSON output

3. **Update workflow file** (`.github/workflows/deploy.yml`)
   - Change `ACR_NAME` to your actual ACR name
   - Change `AKS_CLUSTER_NAME` to your actual AKS name

### **Phase 4: Practice LLMOps!** 🎯

Now the magic happens - **automatic deployments**:

1. **Make a code change** in `app/main.py`
   ```python
   # Change line 15, add a new knowledge item:
   KNOWLEDGE_BASE = {
       "insurance": "Insurance protects you from financial loss...",
       "claim": "A claim is a request for payment...",
       "premium": "Premium is the amount you pay...",
       "deductible": "Amount you pay before insurance kicks in."  # NEW!
   }
   ```

2. **Commit and push**
   ```bash
   git add app/main.py
   git commit -m "Add deductible info"
   git push origin main
   ```

3. **Watch the magic** ✨
   - GitHub Actions automatically:
     - Builds new Docker image
     - Pushes to Azure Container Registry
     - Deploys to AKS
     - Does zero-downtime rolling update
   
4. **Check deployment**
   ```bash
   kubectl get pods
   kubectl get service rag-chat-service
   ```

## 🎯 Learning Exercises

### **Exercise 1: Version Rollback**
```bash
# See deployment history
kubectl rollout history deployment/rag-chat-app

# Rollback to previous version
kubectl rollout undo deployment/rag-chat-app
```

### **Exercise 2: Scale Your App**
```bash
# Scale to 5 replicas
kubectl scale deployment/rag-chat-app --replicas=5

# Watch it scale
kubectl get pods -w
```

### **Exercise 3: View Logs**
```bash
# Get pod name
kubectl get pods

# View logs
kubectl logs <pod-name>
```

### **Exercise 4: Add Health Monitoring**
The app already has `/health` endpoint. Test it:
```bash
# Get service IP
kubectl get service rag-chat-service

# Test health check
curl http://<EXTERNAL-IP>/health
```

## 🔍 How It All Works Together

```
Developer → Git Push → GitHub Actions → Build Docker Image → 
Push to ACR → Deploy to AKS → Users Access App
```

**Detailed Flow:**
1. You change code in `main.py`
2. Push to GitHub
3. GitHub Actions triggers automatically
4. Builds Docker image with your changes
5. Pushes image to Azure Container Registry
6. Updates Kubernetes deployment
7. AKS does rolling update (no downtime!)
8. New version is live!

## 🛠️ Troubleshooting

**Pipeline fails?**
```bash
# Check GitHub Actions logs in your repo
```

**Can't access app?**
```bash
# Get service status
kubectl get service rag-chat-service

# If External IP is pending, wait a few minutes
```

**Pods not starting?**
```bash
# Check pod status
kubectl describe pod <pod-name>

# Check logs
kubectl logs <pod-name>
```

## 🎓 Key Concepts Explained

**Docker**: Packages your app + dependencies into a container that runs anywhere

**Kubernetes**: Manages many containers - scaling, health checks, updates

**ACR**: Azure's Docker image storage - like GitHub for containers

**AKS**: Managed Kubernetes on Azure - Azure handles the hard parts

**CI/CD**: Continuous Integration/Continuous Deployment - automate everything!

**Rolling Update**: Deploy new version gradually, keep old version running until new one is ready

## 🚀 Next Level Challenges

1. **Add real Azure OpenAI integration** (replace simulated RAG)
2. **Add tests** to the CI/CD pipeline
3. **Add monitoring** with Application Insights
4. **Add API Management** (APIM) for rate limiting
5. **Add staging environment** before production

## 📖 Further Learning

- [Kubernetes Basics](https://kubernetes.io/docs/tutorials/)
- [Docker Getting Started](https://docs.docker.com/get-started/)
- [Azure Bicep](https://learn.microsoft.com/azure/azure-resource-manager/bicep/)
- [GitHub Actions](https://docs.github.com/actions)

---

**Remember**: The best way to learn is by doing. Break things, fix them, experiment! 🎉

**Questions?** Review the comments in each file - they explain what every piece does!
