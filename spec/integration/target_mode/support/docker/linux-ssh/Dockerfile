# Minimal Ubuntu image with OpenSSH server for target-mode transport integration tests.
# An SSH public key is injected at build time via the SSH_PUB_KEY build argument.
FROM ubuntu:22.04

ARG SSH_PUB_KEY

RUN apt-get update -qq && \
    apt-get install -y -qq --no-install-recommends openssh-server=1:8.9p1-3ubuntu0.5 && \
    rm -rf /var/lib/apt/lists/* && \
    mkdir -p /run/sshd /root/.ssh && \
    chmod 700 /root/.ssh && \
    useradd -m -s /usr/sbin/nologin appuser

RUN echo "$SSH_PUB_KEY" > /root/.ssh/authorized_keys && \
    chmod 600 /root/.ssh/authorized_keys

# Allow root login and disable PAM (not available in containers)
RUN sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' /etc/ssh/sshd_config && \
    sed -i 's/^UsePAM yes/UsePAM no/' /etc/ssh/sshd_config && \
    sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s CMD /bin/true
USER appuser
CMD ["/usr/sbin/sshd", "-D", "-e"]
