# VM test for nix/module.nix:  nix build .#checks.x86_64-linux.module
#
# Boots NixOS with the module (domains under .localhost, so Caddy uses its
# internal CA instead of ACME) and checks that
# - the deploy key gets no shell and no other command
# - a deploy over SSH goes live, keeps routes and cache headers working, and
#   rejects bundles with symlinks or without index.html
# - rollback switches back to the previous release
# - the app proxy reaches an upstream on 127.0.0.1:8080
{ pkgs, module }:
let
  keys = pkgs.runCommand "fqw-test-keys" { nativeBuildInputs = [ pkgs.openssh ]; } ''
    mkdir $out
    ssh-keygen -q -t ed25519 -N "" -C ci -f $out/id
  '';
  sha1 = "1111111111111111111111111111111111111111";
  sha2 = "2222222222222222222222222222222222222222";
in
pkgs.testers.runNixOSTest {
  name = "finanzquest-website-module";
  nodes.machine = {
    imports = [ module ];
    services.openssh.enable = true;
    services.caddy.globalConfig = "skip_install_trust";
    services.finanzquest-website = {
      enable = true;
      domain = "site.localhost";
      redirectDomains = [ "www.site.localhost" ];
      deployKeys = [ (builtins.readFile "${keys}/id.pub") ];
      keepReleases = 2;
      appProxy = {
        enable = true;
        domain = "app.site.localhost";
      };
    };
    # stand-in for the app's Caddy
    systemd.services.fake-app = {
      wantedBy = [ "multi-user.target" ];
      script = ''
        mkdir -p /tmp/app && echo app-ok > /tmp/app/index.html
        exec ${pkgs.python3}/bin/python3 -m http.server 8080 --bind 127.0.0.1 -d /tmp/app
      '';
    };
    users.users.tester.isNormalUser = true;
  };

  testScript = ''
    machine.wait_for_unit("caddy.service")
    machine.wait_for_unit("sshd.service")
    machine.wait_for_unit("fake-app.service")
    machine.wait_for_open_port(443)

    machine.succeed("install -d -m700 -o tester /home/tester/.ssh")
    machine.succeed("install -m600 -o tester ${keys}/id /home/tester/.ssh/id")
    ssh = ("sudo -u tester ssh -i /home/tester/.ssh/id -o StrictHostKeyChecking=no "
           "-o BatchMode=yes finanzquest-website@localhost")

    def build(name, marker):
        machine.succeed(
            f"rm -rf /tmp/{name} && mkdir -p /tmp/{name}/_app/immutable /tmp/{name}/impressum"
            f" && echo {marker} > /tmp/{name}/index.html"
            f" && echo impressum-{marker} > /tmp/{name}/impressum.html"
            f" && echo 'x' > /tmp/{name}/_app/immutable/a.js"
            f" && tar -C /tmp/{name} -czf /tmp/{name}.tgz ."
        )

    def curl(host, path="/"):
        return (f"curl -sk --resolve {host}:443:127.0.0.1 https://{host}{path}")

    with subtest("deploy key is restricted to the deploy command"):
        out = machine.fail(f"{ssh} 'id; touch /tmp/pwned' 2>&1")
        assert "may only run: deploy" in out, out
        machine.fail("test -e /tmp/pwned")
        out = machine.fail(f"{ssh} 'deploy abc tester' 2>&1")
        assert "may only run: deploy" in out, out
        machine.succeed("grep -q '^restrict,command=' /etc/ssh/authorized_keys.d/finanzquest-website")

    with subtest("deploy goes live"):
        build("b1", "release-one")
        machine.succeed(f"{ssh} 'deploy ${sha1} tester' < /tmp/b1.tgz")
        machine.wait_until_succeeds(f"{curl('site.localhost')} | grep -q release-one", timeout=60)
        machine.succeed(f"{curl('site.localhost', '/impressum')} | grep -q impressum-release-one")
        machine.succeed(f"{curl('site.localhost', '/_app/immutable/a.js')} -D - -o /dev/null | grep -i 'immutable' >/dev/null")
        machine.succeed(f"{curl('www.site.localhost')} -D - -o /dev/null | grep -i 'location: https://site.localhost/' >/dev/null")

    with subtest("bad bundles are rejected, live release untouched"):
        machine.succeed("rm -rf /tmp/bad && mkdir /tmp/bad && echo x > /tmp/bad/other.html && tar -C /tmp/bad -czf /tmp/bad.tgz .")
        out = machine.fail(f"{ssh} 'deploy ${sha2} tester' < /tmp/bad.tgz 2>&1")
        assert "index.html" in out, out
        machine.succeed("echo x > /tmp/bad/index.html && ln -s /etc/shadow /tmp/bad/leak && tar -C /tmp/bad -czf /tmp/bad.tgz .")
        out = machine.fail(f"{ssh} 'deploy ${sha2} tester' < /tmp/bad.tgz 2>&1")
        assert "regular files" in out, out
        machine.succeed(f"{curl('site.localhost')} | grep -q release-one")

    with subtest("second deploy, then rollback"):
        build("b2", "release-two")
        machine.succeed(f"{ssh} 'deploy ${sha2} tester' < /tmp/b2.tgz")
        machine.succeed(f"{curl('site.localhost')} | grep -q release-two")
        machine.succeed("sudo -iu finanzquest-website finanzquest-website-ctl rollback")
        machine.succeed(f"{curl('site.localhost')} | grep -q release-one")
        out = machine.succeed("sudo -iu finanzquest-website finanzquest-website-ctl list")
        assert "* ${sha1}" in out, out

    with subtest("files are not world-readable"):
        # symlinks (`current`) always show 0777; their targets are checked
        out = machine.succeed("find /var/lib/finanzquest-website ! -type l -perm -o=r")
        assert out.strip() == "", out

    with subtest("app proxy"):
        machine.succeed(f"{curl('app.site.localhost')} | grep -q app-ok")
  '';
}
