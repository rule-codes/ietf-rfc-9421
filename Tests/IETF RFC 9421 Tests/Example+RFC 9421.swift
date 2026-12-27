extension Example {

    static let all: [Example] = [
        Example(
            name: "section 2 4, a signed response",
            label: "reqres",
            message: """
                HTTP/1.1 503 Service Unavailable
                Date: Tue, 20 Apr 2021 02:07:56 GMT
                Content-Type: application/json
                Content-Length: 62
                Content-Digest: sha-512=:0Y6iCBzGg5rZtoXS95Ijz03mslf6KAMCloESHObfwnHJDbkkWWQz6PhhU9kxsTbARtY2PTBOzq2\
                4uJFpHsMuAg==:
                Signature-Input: reqres=("@status" "content-digest" "content-type" "@authority";req "@method";req "@\
                path";req "content-digest";req);created=1618884479;keyid="test-key-ecc-p256"
                Signature: reqres=:dMT/A/76ehrdBTD/2Xx8QuKV6FoyzEP/I9hdzKN8LQJLNgzU4W767HK05rx1i8meNQQgQPgQp8wq2ive3\
                tV5Ag==:
                """,
            base: """
                "@status": 503
                "content-digest": sha-512=:0Y6iCBzGg5rZtoXS95Ijz03mslf6KAMCloESHObfwnHJDbkkWWQz6PhhU9kxsTbARtY2PTBOz\
                q24uJFpHsMuAg==:
                "content-type": application/json
                "@authority";req: example.com
                "@method";req: POST
                "@path";req: /foo
                "content-digest";req: sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyeal\
                dVLvRwEmTHWXvJwew==:
                "@signature-params": ("@status" "content-digest" "content-type" "@authority";req "@method";req "@pat\
                h";req "content-digest";req);created=1618884479;keyid="test-key-ecc-p256"
                """,
            request: """
                POST /foo?param=Value&Pet=dog HTTP/1.1
                Host: example.com
                Date: Tue, 20 Apr 2021 02:07:55 GMT
                Content-Digest: sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLvRw\
                EmTHWXvJwew==:
                Content-Type: application/json
                Content-Length: 18
                """
        ),
        Example(
            name: "section 2 4, a signed request",
            label: "sig1",
            message: """
                POST /foo?param=Value&Pet=dog HTTP/1.1
                Host: example.com
                Date: Tue, 20 Apr 2021 02:07:55 GMT
                Content-Digest: sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLvRw\
                EmTHWXvJwew==:
                Content-Type: application/json
                Content-Length: 18
                Signature-Input: sig1=("@method" "@authority" "@path" "@query" "content-digest" "content-type" "cont\
                ent-length");created=1618884475;keyid="test-key-rsa-pss"
                Signature: sig1=:e8UJ5wMiRaonlth5ERtE8GIiEH7Akcr493nQ07VPNo6y3qvjdKt0fo8VHO8xXDjmtYoatGYBGJVlMfIp06e\
                VMEyNW2I4vN7XDAz7m5v1108vGzaDljrd0H8+SJ28g7bzn6h2xeL/8q+qUwahWA/JmC8aOC9iVnwbOKCc0WSrLgWQwTY6VLp42Qt\
                7jjhYT5W7/wCvfK9A1VmHH1lJXsV873Z6hpxesd50PSmO+xaNeYvDLvVdZlhtw5PCtUYzKjHqwmaQ6DEuM8udRjYsoNqp2xZKcuC\
                O1nKc0V3RjpqMZLuuyVbHDAbCzr0pg2d2VM/OC33JAU7meEjjaNz+d7LWPg==:
                """
        ),
        Example(
            name: "section 2 4, a signed response to a signed request",
            label: "reqres",
            message: """
                HTTP/1.1 503 Service Unavailable
                Date: Tue, 20 Apr 2021 02:07:56 GMT
                Content-Type: application/json
                Content-Length: 62
                Content-Digest: sha-512=:0Y6iCBzGg5rZtoXS95Ijz03mslf6KAMCloESHObfwnHJDbkkWWQz6PhhU9kxsTbARtY2PTBOzq2\
                4uJFpHsMuAg==:
                Signature-Input: reqres=("@status" "content-digest" "content-type" "@authority";req "@method";req "@\
                path";req "@query";req "content-digest";req "content-type";req "content-length";req);created=1618884\
                479;keyid="test-key-ecc-p256"
                Signature: reqres=:C73J41GVKc+TYXbSobvZf0CmNcptRiWN+NY1Or0A36ISg6ymdRN6ZgR2QfrtopFNzqAyv+CeWrMsNbcV2\
                Ojsgg==:
                """,
            base: """
                "@status": 503
                "content-digest": sha-512=:0Y6iCBzGg5rZtoXS95Ijz03mslf6KAMCloESHObfwnHJDbkkWWQz6PhhU9kxsTbARtY2PTBOz\
                q24uJFpHsMuAg==:
                "content-type": application/json
                "@authority";req: example.com
                "@method";req: POST
                "@path";req: /foo
                "@query";req: ?param=Value&Pet=dog
                "content-digest";req: sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyeal\
                dVLvRwEmTHWXvJwew==:
                "content-type";req: application/json
                "content-length";req: 18
                "@signature-params": ("@status" "content-digest" "content-type" "@authority";req "@method";req "@pat\
                h";req "@query";req "content-digest";req "content-type";req "content-length";req);created=1618884479\
                ;keyid="test-key-ecc-p256"
                """,
            request: """
                POST /foo?param=Value&Pet=dog HTTP/1.1
                Host: example.com
                Date: Tue, 20 Apr 2021 02:07:55 GMT
                Content-Digest: sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLvRw\
                EmTHWXvJwew==:
                Content-Type: application/json
                Content-Length: 18
                Signature-Input: sig1=("@method" "@authority" "@path" "@query" "content-digest" "content-type" "cont\
                ent-length");created=1618884475;keyid="test-key-rsa-pss"
                Signature: sig1=:e8UJ5wMiRaonlth5ERtE8GIiEH7Akcr493nQ07VPNo6y3qvjdKt0fo8VHO8xXDjmtYoatGYBGJVlMfIp06e\
                VMEyNW2I4vN7XDAz7m5v1108vGzaDljrd0H8+SJ28g7bzn6h2xeL/8q+qUwahWA/JmC8aOC9iVnwbOKCc0WSrLgWQwTY6VLp42Qt\
                7jjhYT5W7/wCvfK9A1VmHH1lJXsV873Z6hpxesd50PSmO+xaNeYvDLvVdZlhtw5PCtUYzKjHqwmaQ6DEuM8udRjYsoNqp2xZKcuC\
                O1nKc0V3RjpqMZLuuyVbHDAbCzr0pg2d2VM/OC33JAU7meEjjaNz+d7LWPg==:
                """
        ),
        Example(
            name: "section 3 2",
            label: "sig1",
            message: """
                POST /foo?param=Value&Pet=dog HTTP/1.1
                Host: example.com
                Date: Tue, 20 Apr 2021 02:07:55 GMT
                Content-Type: application/json
                Content-Digest: sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLvRw\
                EmTHWXvJwew==:
                Content-Length: 18
                Signature-Input: sig1=("@method" "@authority" "@path" "content-digest" "content-length" "content-typ\
                e");created=1618884473;keyid="test-key-rsa-pss"
                Signature: sig1=:HIbjHC5rS0BYaa9v4QfD4193TORw7u9edguPh0AW3dMq9WImrlFrCGUDih47vAxi4L2YRZ3XMJc1uOKk/J0\
                ZmZ+wcta4nKIgBkKq0rM9hs3CQyxXGxHLMCy8uqK488o+9jrptQ+xFPHK7a9sRL1IXNaagCNN3ZxJsYapFj+JXbmaI5rtAdSfSvz\
                PuBCh+ARHBmWuNo1UzVVdHXrl8ePL4cccqlazIJdC4QEjrF+Sn4IxBQzTZsL9y9TP5FsZYzHvDqbInkTNigBcE9cKOYNFCn4D/WM\
                7F6TNuZO9EgtzepLWcjTymlHzK7aXq6Am6sfOrpIC49yXjj3ae6HRalVc/g==:
                """,
            base: """
                "@method": POST
                "@authority": example.com
                "@path": /foo
                "content-digest": sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLv\
                RwEmTHWXvJwew==:
                "content-length": 18
                "content-type": application/json
                "@signature-params": ("@method" "@authority" "@path" "content-digest" "content-length" "content-type\
                ");created=1618884473;keyid="test-key-rsa-pss"
                """
        ),
        Example(
            name: "section 4 3, the client",
            label: "sig1",
            message: """
                POST /foo?param=Value&Pet=dog HTTP/1.1
                Host: example.com
                Date: Tue, 20 Apr 2021 02:07:55 GMT
                Content-Type: application/json
                Content-Length: 18
                Content-Digest: sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLvRw\
                EmTHWXvJwew==:
                Signature-Input: sig1=("@method" "@authority" "@path" "content-digest" "content-type" "content-lengt\
                h");created=1618884475;keyid="test-key-ecc-p256"
                Signature: sig1=:X5spyd6CFnAG5QnDyHfqoSNICd+BUP4LYMz2Q0JXlb//4Ijpzp+kve2w4NIyqeAuM7jTDX+sNalzA8ESSaH\
                D3A==:
                """
        ),
        Example(
            name: "section 4 3, the proxy",
            label: "proxy_sig",
            message: """
                POST /foo?param=Value&Pet=dog HTTP/1.1
                Host: origin.host.internal.example
                Date: Tue, 20 Apr 2021 02:07:56 GMT
                Content-Type: application/json
                Content-Length: 18
                Forwarded: for=192.0.2.123;host=example.com;proto=https
                Content-Digest: sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLvRw\
                EmTHWXvJwew==:
                Signature-Input: sig1=("@method" "@authority" "@path" "content-digest" "content-type" "content-lengt\
                h");created=1618884475;keyid="test-key-ecc-p256", proxy_sig=("@method" "@authority" "@path" "content\
                -digest" "content-type" "content-length" "forwarded");created=1618884480;keyid="test-key-rsa";alg="r\
                sa-v1_5-sha256";expires=1618884540
                Signature: sig1=:X5spyd6CFnAG5QnDyHfqoSNICd+BUP4LYMz2Q0JXlb//4Ijpzp+kve2w4NIyqeAuM7jTDX+sNalzA8ESSaH\
                D3A==:, proxy_sig=:S6ZzPXSdAMOPjN/6KXfXWNO/f7V6cHm7BXYUh3YD/fRad4BCaRZxP+JH+8XY1I6+8Cy+CM5g92iHgxtRP\
                z+MjniOaYmdkDcnL9cCpXJleXsOckpURl49GwiyUpZ10KHgOEe11sx3G2gxI8S0jnxQB+Pu68U9vVcasqOWAEObtNKKZd8tSFu7L\
                B5YAv0RAGhB8tmpv7sFnIm9y+7X5kXQfi8NMaZaA8i2ZHwpBdg7a6CMfwnnrtflzvZdXAsD3LH2TwevU+/PBPv0B6NMNk93wUs/v\
                fJvye+YuI87HU38lZHowtznbLVdp770I6VHR6WfgS9ddzirrswsE1w5o0LV/g==:
                """,
            base: """
                "@method": POST
                "@authority": origin.host.internal.example
                "@path": /foo
                "content-digest": sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLv\
                RwEmTHWXvJwew==:
                "content-type": application/json
                "content-length": 18
                "forwarded": for=192.0.2.123;host=example.com;proto=https
                "@signature-params": ("@method" "@authority" "@path" "content-digest" "content-type" "content-length\
                " "forwarded");created=1618884480;keyid="test-key-rsa";alg="rsa-v1_5-sha256";expires=1618884540
                """
        ),
        Example(
            name: "B 2 1",
            label: "sig-b21",
            message: """
                POST /foo?param=Value&Pet=dog HTTP/1.1
                Host: example.com
                Date: Tue, 20 Apr 2021 02:07:55 GMT
                Content-Type: application/json
                Content-Digest: sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLvRw\
                EmTHWXvJwew==:
                Content-Length: 18
                Signature-Input: sig-b21=();created=1618884473;keyid="test-key-rsa-pss";nonce="b3k2pp5k7z-50gnwp.yem\
                d"
                Signature: sig-b21=:d2pmTvmbncD3xQm8E9ZV2828BjQWGgiwAaw5bAkgibUopemLJcWDy/lkbbHAve4cRAtx31Iq786U7it+\
                +wgGxbtRxf8Udx7zFZsckzXaJMkA7ChG52eSkFxykJeNqsrWH5S+oxNFlD4dzVuwe8DhTSja8xxbR/Z2cOGdCbzR72rgFWhzx2Vj\
                BqJzsPLMIQKhO4DGezXehhWwE56YCE+O6c0mKZsfxVrogUvA4HELjVKWmAvtl6UnCh8jYzuVG5WSb/QEVPnP5TmcAnLH1g+s++v6\
                d4s8m0gCw1fV5/SITLq9mhho8K3+7EPYTU8IU1bLhdxO5Nyt8C8ssinQ98Xw9Q==:
                """,
            base: """
                "@signature-params": ();created=1618884473;keyid="test-key-rsa-pss";nonce="b3k2pp5k7z-50gnwp.yemd"
                """
        ),
        Example(
            name: "B 2 2",
            label: "sig-b22",
            message: """
                POST /foo?param=Value&Pet=dog HTTP/1.1
                Host: example.com
                Date: Tue, 20 Apr 2021 02:07:55 GMT
                Content-Type: application/json
                Content-Digest: sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLvRw\
                EmTHWXvJwew==:
                Content-Length: 18
                Signature-Input: sig-b22=("@authority" "content-digest" "@query-param";name="Pet");created=161888447\
                3;keyid="test-key-rsa-pss";tag="header-example"
                Signature: sig-b22=:LjbtqUbfmvjj5C5kr1Ugj4PmLYvx9wVjZvD9GsTT4F7GrcQEdJzgI9qHxICagShLRiLMlAJjtq6N4CDf\
                KtjvuJyE5qH7KT8UCMkSowOB4+ECxCmT8rtAmj/0PIXxi0A0nxKyB09RNrCQibbUjsLS/2YyFYXEu4TRJQzRw1rLEuEfY17SARYh\
                pTlaqwZVtR8NV7+4UKkjqpcAoFqWFQh62s7Cl+H2fjBSpqfZUJcsIk4N6wiKYd4je2U/lankenQ99PZfB4jY3I5rSV2DSBVkSFsU\
                RIjYErOs0tFTQosMTAoxk//0RoKUqiYY8Bh0aaUEb0rQl3/XaVe4bXTugEjHSw==:
                """,
            base: """
                "@authority": example.com
                "content-digest": sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLv\
                RwEmTHWXvJwew==:
                "@query-param";name="Pet": dog
                "@signature-params": ("@authority" "content-digest" "@query-param";name="Pet");created=1618884473;ke\
                yid="test-key-rsa-pss";tag="header-example"
                """
        ),
        Example(
            name: "B 2 3",
            label: "sig-b23",
            message: """
                POST /foo?param=Value&Pet=dog HTTP/1.1
                Host: example.com
                Date: Tue, 20 Apr 2021 02:07:55 GMT
                Content-Type: application/json
                Content-Digest: sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLvRw\
                EmTHWXvJwew==:
                Content-Length: 18
                Signature-Input: sig-b23=("date" "@method" "@path" "@query" "@authority" "content-type" "content-dig\
                est" "content-length");created=1618884473;keyid="test-key-rsa-pss"
                Signature: sig-b23=:bbN8oArOxYoyylQQUU6QYwrTuaxLwjAC9fbY2F6SVWvh0yBiMIRGOnMYwZ/5MR6fb0Kh1rIRASVxFkeG\
                t683+qRpRRU5p2voTp768ZrCUb38K0fUxN0O0iC59DzYx8DFll5GmydPxSmme9v6ULbMFkl+V5B1TP/yPViV7KsLNmvKiLJH1pFk\
                h/aYA2HXXZzNBXmIkoQoLd7YfW91kE9o/CCoC1xMy7JA1ipwvKvfrs65ldmlu9bpG6A9BmzhuzF8Eim5f8ui9eH8LZH896+QIF61\
                ka39VBrohr9iyMUJpvRX2Zbhl5ZJzSRxpJyoEZAFL2FUo5fTIztsDZKEgM4cUA==:
                """,
            base: """
                "date": Tue, 20 Apr 2021 02:07:55 GMT
                "@method": POST
                "@path": /foo
                "@query": ?param=Value&Pet=dog
                "@authority": example.com
                "content-type": application/json
                "content-digest": sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLv\
                RwEmTHWXvJwew==:
                "content-length": 18
                "@signature-params": ("date" "@method" "@path" "@query" "@authority" "content-type" "content-digest\
                " "content-length");created=1618884473;keyid="test-key-rsa-pss"
                """
        ),
        Example(
            name: "B 2 4",
            label: "sig-b24",
            message: """
                HTTP/1.1 200 OK
                Date: Tue, 20 Apr 2021 02:07:56 GMT
                Content-Type: application/json
                Content-Digest: sha-512=:mEWXIS7MaLRuGgxOBdODa3xqM1XdEvxoYhvlCFJ41QJgJc4GTsPp29l5oGX69wWdXymyU0rjJua\
                hq4l5aGgfLQ==:
                Content-Length: 23
                Signature-Input: sig-b24=("@status" "content-type" "content-digest" "content-length");created=161888\
                4473;keyid="test-key-ecc-p256"
                Signature: sig-b24=:wNmSUAhwb5LxtOtOpNa6W5xj067m5hFrj0XQ4fvpaCLx0NKocgPquLgyahnzDnDAUy5eCdlYUEkLIj+3\
                2oiasw==:
                """,
            base: """
                "@status": 200
                "content-type": application/json
                "content-digest": sha-512=:mEWXIS7MaLRuGgxOBdODa3xqM1XdEvxoYhvlCFJ41QJgJc4GTsPp29l5oGX69wWdXymyU0rjJ\
                uahq4l5aGgfLQ==:
                "content-length": 23
                "@signature-params": ("@status" "content-type" "content-digest" "content-length");created=1618884473\
                ;keyid="test-key-ecc-p256"
                """
        ),
        Example(
            name: "B 2 5",
            label: "sig-b25",
            message: """
                POST /foo?param=Value&Pet=dog HTTP/1.1
                Host: example.com
                Date: Tue, 20 Apr 2021 02:07:55 GMT
                Content-Type: application/json
                Content-Digest: sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLvRw\
                EmTHWXvJwew==:
                Content-Length: 18
                Signature-Input: sig-b25=("date" "@authority" "content-type");created=1618884473;keyid="test-shared-\
                secret"
                Signature: sig-b25=:pxcQw6G3AjtMBQjwo8XzkZf/bws5LelbaMk5rGIGtE8=:
                """,
            base: """
                "date": Tue, 20 Apr 2021 02:07:55 GMT
                "@authority": example.com
                "content-type": application/json
                "@signature-params": ("date" "@authority" "content-type");created=1618884473;keyid="test-shared-secr\
                et"
                """
        ),
        Example(
            name: "B 2 6",
            label: "sig-b26",
            message: """
                POST /foo?param=Value&Pet=dog HTTP/1.1
                Host: example.com
                Date: Tue, 20 Apr 2021 02:07:55 GMT
                Content-Type: application/json
                Content-Digest: sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLvRw\
                EmTHWXvJwew==:
                Content-Length: 18
                Signature-Input: sig-b26=("date" "@method" "@path" "@authority" "content-type" "content-length");cre\
                ated=1618884473;keyid="test-key-ed25519"
                Signature: sig-b26=:wqcAqbmYJ2ji2glfAMaRy4gruYYnx2nEFN2HN6jrnDnQCK1u02Gb04v9EDgwUPiu4A0w6vuQv5lIp5WP\
                pBKRCw==:
                """,
            base: """
                "date": Tue, 20 Apr 2021 02:07:55 GMT
                "@method": POST
                "@path": /foo
                "@authority": example.com
                "content-type": application/json
                "content-length": 18
                "@signature-params": ("date" "@method" "@path" "@authority" "content-type" "content-length");created\
                =1618884473;keyid="test-key-ed25519"
                """
        ),
        Example(
            name: "B 3",
            label: "ttrp",
            message: """
                POST /foo?param=Value&Pet=dog HTTP/1.1
                Host: service.internal.example
                Date: Tue, 20 Apr 2021 02:07:55 GMT
                Content-Type: application/json
                Content-Length: 18
                Client-Cert: :MIIBqDCCAU6gAwIBAgIBBzAKBggqhkjOPQQDAjA6MRswGQYDVQQKDBJMZXQncyBBdXRoZW50aWNhdGUxGzAZBg\
                NVBAMMEkxBIEludGVybWVkaWF0ZSBDQTAeFw0yMDAxMTQyMjU1MzNaFw0yMTAxMjMyMjU1MzNaMA0xCzAJBgNVBAMMAkJDMFkwEw\
                YHKoZIzj0CAQYIKoZIzj0DAQcDQgAE8YnXXfaUgmnMtOXU/IncWalRhebrXmckC8vdgJ1p5Be5F/3YC8OthxM4+k1M6aEAEFcGzk\
                JiNy6J84y7uzo9M6NyMHAwCQYDVR0TBAIwADAfBgNVHSMEGDAWgBRm3WjLa38lbEYCuiCPct0ZaSED2DAOBgNVHQ8BAf8EBAMCBs\
                AwEwYDVR0lBAwwCgYIKwYBBQUHAwIwHQYDVR0RAQH/BBMwEYEPYmRjQGV4YW1wbGUuY29tMAoGCCqGSM49BAMCA0gAMEUCIBHda/\
                r1vaL6G3VliL4/Di6YK0Q6bMjeSkC3dFCOOB8TAiEAx/kHSB4urmiZ0NX5r5XarmPk0wmuydBVoU4hBVZ1yhk=:
                Signature-Input: ttrp=("@path" "@query" "@method" "@authority" "client-cert");created=1618884473;key\
                id="test-key-ecc-p256"
                Signature: ttrp=:xVMHVpawaAC/0SbHrKRs9i8I3eOs5RtTMGCWXm/9nvZzoHsIg6Mce9315T6xoklyy0yzhD9ah4JHRwMLOgm\
                izw==:
                """,
            base: """
                "@path": /foo
                "@query": ?param=Value&Pet=dog
                "@method": POST
                "@authority": service.internal.example
                "client-cert": :MIIBqDCCAU6gAwIBAgIBBzAKBggqhkjOPQQDAjA6MRswGQYDVQQKDBJMZXQncyBBdXRoZW50aWNhdGUxGzAZ\
                BgNVBAMMEkxBIEludGVybWVkaWF0ZSBDQTAeFw0yMDAxMTQyMjU1MzNaFw0yMTAxMjMyMjU1MzNaMA0xCzAJBgNVBAMMAkJDMFkw\
                EwYHKoZIzj0CAQYIKoZIzj0DAQcDQgAE8YnXXfaUgmnMtOXU/IncWalRhebrXmckC8vdgJ1p5Be5F/3YC8OthxM4+k1M6aEAEFcG\
                zkJiNy6J84y7uzo9M6NyMHAwCQYDVR0TBAIwADAfBgNVHSMEGDAWgBRm3WjLa38lbEYCuiCPct0ZaSED2DAOBgNVHQ8BAf8EBAMC\
                BsAwEwYDVR0lBAwwCgYIKwYBBQUHAwIwHQYDVR0RAQH/BBMwEYEPYmRjQGV4YW1wbGUuY29tMAoGCCqGSM49BAMCA0gAMEUCIBHd\
                a/r1vaL6G3VliL4/Di6YK0Q6bMjeSkC3dFCOOB8TAiEAx/kHSB4urmiZ0NX5r5XarmPk0wmuydBVoU4hBVZ1yhk=:
                "@signature-params": ("@path" "@query" "@method" "@authority" "client-cert");created=1618884473;keyi\
                d="test-key-ecc-p256"
                """
        ),
        Example(
            name: "B 4, the message",
            label: "transform",
            message: """
                GET /demo?name1=Value1&Name2=value2 HTTP/1.1
                Host: example.org
                Date: Fri, 15 Jul 2022 14:24:55 GMT
                Accept: application/json
                Accept: */*
                Signature-Input: transform=("@method" "@path" "@authority" "accept");created=1618884473;keyid="test-\
                key-ed25519"
                Signature: transform=:ZT1kooQsEHpZ0I1IjCqtQppOmIqlJPeo7DHR3SoMn0s5JZ1eRGS0A+vyYP9t/LXlh5QMFFQ6cpLt2m\
                0pmj3NDA==:
                """,
            base: """
                "@method": GET
                "@path": /demo
                "@authority": example.org
                "accept": application/json, */*
                "@signature-params": ("@method" "@path" "@authority" "accept");created=1618884473;keyid="test-key-ed\
                25519"
                """
        ),
        Example(
            name: "B 4, a field and a query parameter added",
            label: "transform",
            message: """
                GET /demo?name1=Value1&Name2=value2&param=added HTTP/1.1
                Host: example.org
                Date: Fri, 15 Jul 2022 14:24:55 GMT
                Accept: application/json
                Accept: */*
                Accept-Language: en-US,en;q=0.5
                Signature-Input: transform=("@method" "@path" "@authority" "accept");created=1618884473;keyid="test-\
                key-ed25519"
                Signature: transform=:ZT1kooQsEHpZ0I1IjCqtQppOmIqlJPeo7DHR3SoMn0s5JZ1eRGS0A+vyYP9t/LXlh5QMFFQ6cpLt2m\
                0pmj3NDA==:
                """,
            base: """
                "@method": GET
                "@path": /demo
                "@authority": example.org
                "accept": application/json, */*
                "@signature-params": ("@method" "@path" "@authority" "accept");created=1618884473;keyid="test-key-ed\
                25519"
                """
        ),
        Example(
            name: "B 4, fields removed and joined",
            label: "transform",
            message: """
                GET /demo?name1=Value1&Name2=value2 HTTP/1.1
                Host: example.org
                Referer: https://developer.example.org/demo
                Accept: application/json, */*
                Signature-Input: transform=("@method" "@path" "@authority" "accept");created=1618884473;keyid="test-\
                key-ed25519"
                Signature: transform=:ZT1kooQsEHpZ0I1IjCqtQppOmIqlJPeo7DHR3SoMn0s5JZ1eRGS0A+vyYP9t/LXlh5QMFFQ6cpLt2m\
                0pmj3NDA==:
                """,
            base: """
                "@method": GET
                "@path": /demo
                "@authority": example.org
                "accept": application/json, */*
                "@signature-params": ("@method" "@path" "@authority" "accept");created=1618884473;keyid="test-key-ed\
                25519"
                """
        ),
        Example(
            name: "B 4, fields in another order",
            label: "transform",
            message: """
                GET /demo?name1=Value1&Name2=value2 HTTP/1.1
                Accept: application/json
                Accept: */*
                Date: Fri, 15 Jul 2022 14:24:55 GMT
                Host: example.org
                Signature-Input: transform=("@method" "@path" "@authority" "accept");created=1618884473;keyid="test-\
                key-ed25519"
                Signature: transform=:ZT1kooQsEHpZ0I1IjCqtQppOmIqlJPeo7DHR3SoMn0s5JZ1eRGS0A+vyYP9t/LXlh5QMFFQ6cpLt2m\
                0pmj3NDA==:
                """,
            base: """
                "@method": GET
                "@path": /demo
                "@authority": example.org
                "accept": application/json, */*
                "@signature-params": ("@method" "@path" "@authority" "accept");created=1618884473;keyid="test-key-ed\
                25519"
                """
        ),
    ]

    static let broken: [Example] = [
        Example(
            name: "B 4, another method and authority",
            label: "transform",
            message: """
                POST /demo?name1=Value1&Name2=value2 HTTP/1.1
                Host: example.com
                Date: Fri, 15 Jul 2022 14:24:55 GMT
                Accept: application/json
                Accept: */*
                Signature-Input: transform=("@method" "@path" "@authority" "accept");created=1618884473;keyid="test-\
                key-ed25519"
                Signature: transform=:ZT1kooQsEHpZ0I1IjCqtQppOmIqlJPeo7DHR3SoMn0s5JZ1eRGS0A+vyYP9t/LXlh5QMFFQ6cpLt2m\
                0pmj3NDA==:
                """
        ),
        Example(
            name: "B 4, a field with its values in another order",
            label: "transform",
            message: """
                GET /demo?name1=Value1&Name2=value2 HTTP/1.1
                Host: example.org
                Date: Fri, 15 Jul 2022 14:24:55 GMT
                Accept: */*
                Accept: application/json
                Signature-Input: transform=("@method" "@path" "@authority" "accept");created=1618884473;keyid="test-\
                key-ed25519"
                Signature: transform=:ZT1kooQsEHpZ0I1IjCqtQppOmIqlJPeo7DHR3SoMn0s5JZ1eRGS0A+vyYP9t/LXlh5QMFFQ6cpLt2m\
                0pmj3NDA==:
                """
        ),
        Example(
            name: "section 4 3, the client after the proxy",
            label: "sig1",
            message: """
                POST /foo?param=Value&Pet=dog HTTP/1.1
                Host: origin.host.internal.example
                Date: Tue, 20 Apr 2021 02:07:56 GMT
                Content-Type: application/json
                Content-Length: 18
                Forwarded: for=192.0.2.123;host=example.com;proto=https
                Content-Digest: sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLvRw\
                EmTHWXvJwew==:
                Signature-Input: sig1=("@method" "@authority" "@path" "content-digest" "content-type" "content-lengt\
                h");created=1618884475;keyid="test-key-ecc-p256", proxy_sig=("@method" "@authority" "@path" "content\
                -digest" "content-type" "content-length" "forwarded");created=1618884480;keyid="test-key-rsa";alg="r\
                sa-v1_5-sha256";expires=1618884540
                Signature: sig1=:X5spyd6CFnAG5QnDyHfqoSNICd+BUP4LYMz2Q0JXlb//4Ijpzp+kve2w4NIyqeAuM7jTDX+sNalzA8ESSaH\
                D3A==:, proxy_sig=:S6ZzPXSdAMOPjN/6KXfXWNO/f7V6cHm7BXYUh3YD/fRad4BCaRZxP+JH+8XY1I6+8Cy+CM5g92iHgxtRP\
                z+MjniOaYmdkDcnL9cCpXJleXsOckpURl49GwiyUpZ10KHgOEe11sx3G2gxI8S0jnxQB+Pu68U9vVcasqOWAEObtNKKZd8tSFu7L\
                B5YAv0RAGhB8tmpv7sFnIm9y+7X5kXQfi8NMaZaA8i2ZHwpBdg7a6CMfwnnrtflzvZdXAsD3LH2TwevU+/PBPv0B6NMNk93wUs/v\
                fJvye+YuI87HU38lZHowtznbLVdp770I6VHR6WfgS9ddzirrswsE1w5o0LV/g==:
                """
        ),
    ]

    static let request = """
        POST /foo?param=Value&Pet=dog HTTP/1.1
        Host: example.com
        Date: Tue, 20 Apr 2021 02:07:55 GMT
        Content-Type: application/json
        Content-Digest: sha-512=:WZDPaVn/7XgHaAy8pmojAkGWoRx2UFChF41A2svX+TaPm+AbwAgBWnrIiYllu7BNNyealdVLvRw\
        EmTHWXvJwew==:
        Content-Length: 18
        """

    static let response = """
        HTTP/1.1 200 OK
        Date: Tue, 20 Apr 2021 02:07:56 GMT
        Content-Type: application/json
        Content-Digest: sha-512=:mEWXIS7MaLRuGgxOBdODa3xqM1XdEvxoYhvlCFJ41QJgJc4GTsPp29l5oGX69wWdXymyU0rjJua\
        hq4l5aGgfLQ==:
        Content-Length: 23
        """
}
