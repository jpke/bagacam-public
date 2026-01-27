FROM public.ecr.aws/lambda/python:3.9

# Copy function code
COPY . /var/task

# Install dependencies if requirements.txt exists
RUN if [ -f requirements.txt ]; then pip install -r requirements.txt; fi

# (Optional) If you want to use a different working directory, uncomment below
# WORKDIR /var/task

# Set the CMD to your handler (main.py -> handler function)
CMD ["main.handler"] 