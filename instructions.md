1. Creating environment
python -m venv .venv
uv venv --python 3.14.3

2. Activate
Macos / linux : source .venv/bin/activate
Windows : .venv\Scripts\activate.bat

3. Install requirements for the project
python -m pip install -r requirements.txt
uv pip install -r requirements.txt

4. Review installed packages
uv pip list

5. Freezing Installed Package Versions
pip freeze > req.txt
uv pip freeze > requirements.txt

6. Create model + eval + Classloader + api + stremlit

7. run the application
uvicorn api:app --host 0.0.0.0 --port 8000

8. Dockerfile creation

9. Create Image

"docker images" : shows docker images
"docker ps -a"  : shows container status /shows all containers

"docker build -t loan-approval-app ." : to build docker image
"docker run -d -p 8501:8501 -p 8000:8000 loan-approval-app" : -d -> background (optional) # to run in background


"docker rmi <image-id>" : remove images
"docker rmi 335ac43a1699"

"docker rm <container-id>"
"docker stop <container-id>"

"docker logs -f <container-id>"
docker logs -f 7d95ab7886ba

Test Docker container locally
http://localhost:8501 -> streamlit
http://localhost:8000/docs -> fastapi swagger / docs

stop the docker -> 7d95ab7886ba -> remove the container 7d95ab7886ba -> check the docker images

10. Test Docker container locally