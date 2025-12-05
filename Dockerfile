FROM python:3.12.2

RUN pip install cookiecutter==2.6.0
RUN mkdir /output
WORKDIR /workspace
COPY ./cookiecutter.json .
COPY ./{{cookiecutter.repository_name}} ./{{cookiecutter.repository_name}}

CMD ["cookiecutter", "--no-input", "--overwrite-if-exists", "--keep-project-on-failure", "--output-dir", "/output", "."]