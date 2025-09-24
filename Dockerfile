FROM python:3.13-alpine
LABEL maintainer="2024mt03034@wilp.bits-pilani.ac.in"

ENV PUTHONUNBUFFERED=1

# Copying required files to the container
COPY ./requirements.txt /tmp/requirements.txt
COPY ./requirements.dev.txt /tmp/requirements.dev.txt
COPY ./main.py /main.py

# Port on which the app is running
EXPOSE 8000

# DEV arg can be set to true in docker-compose that may be
# used for development
ARG DEV=false

# Below steps setup dependencies in the container.
# Generating a virtual environment and user.
# Reasoning for this is mentioned in the docs.
RUN python -m venv /py && \
    /py/bin/pip install --upgrade pip && \
    /py/bin/pip install --no-cache-dir -r /tmp/requirements.txt && \
    # If DEV=true, then install dev dependencies
    # Otherwise, do not install them
    if [ $DEV = "true" ]; \
        then /py/bin/pip install --no-cache-dir -r /tmp/requirements.dev.txt ; \
    fi && \
    # Cleaning up the tmp folder
    rm -rf /tmp && \
    # Adding the user to the container without a home directory or auth.
    # This is done to avoid permission issues
    adduser \
        --disabled-password \
        --no-create-home \
        api-app-user

# Adding virtual envirinment to path
ENV PATH="/py/bin:$PATH"

# Assigning the user to run the app
USER api-app-user

# Command to run the app
CMD [ "uvicorn", "main:app", "--host=0.0.0.0", "--port=8000" ]

# Ensures that app is running.
HEALTHCHECK CMD curl --fail http://localhost:8000/api/schema/openapi.json || exit 1