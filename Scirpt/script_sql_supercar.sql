CREATE TABLE Client (
    Id_Client INT AUTO_INCREMENT,
    nom VARCHAR(50) NOT NULL,
    prenom VARCHAR(50) NOT NULL,
    tel VARCHAR(50) DEFAULT NULL,
    email VARCHAR(50) DEFAULT NULL,
    PRIMARY KEY (Id_Client)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Login (
    Id_Login INT AUTO_INCREMENT,
    nomUtil VARCHAR(50) DEFAULT NULL,
    mdp VARCHAR(255) NOT NULL,
    statut VARCHAR(50) NOT NULL,
    dateLogin DATE DEFAULT NULL,
    Id_Client INT NOT NULL,
    PRIMARY KEY (Id_Login),
    UNIQUE KEY uk_login_client (Id_Client),
    FOREIGN KEY (Id_Client) REFERENCES Client(Id_Client)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Marque (
    Id_Marque INT AUTO_INCREMENT,
    nomMarque VARCHAR(50) NOT NULL,
    PRIMARY KEY (Id_Marque)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Voiture (
    Id_Voiture INT AUTO_INCREMENT,
    prix DECIMAL(10,2) NOT NULL,
    estVendu TINYINT(1) NOT NULL,
    origine VARCHAR(50) NOT NULL,
    typeVoiture VARCHAR(50) DEFAULT NULL,
    place INT DEFAULT NULL,
    anneeSortie DATE DEFAULT NULL,
    modele VARCHAR(50) NOT NULL,
    photo VARCHAR(255) DEFAULT NULL,
    Id_Marque INT NOT NULL,
    PRIMARY KEY (Id_Voiture),
    FOREIGN KEY (Id_Marque) REFERENCES Marque(Id_Marque)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Image (
    Id_Image INT,
    image VARCHAR(100) DEFAULT NULL,
    Id_Voiture INT NOT NULL,
    PRIMARY KEY (Id_Image),
    FOREIGN KEY (Id_Voiture) REFERENCES Voiture(Id_Voiture)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Service (
    Id_Service INT AUTO_INCREMENT,
    nom VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    prix VARCHAR(50) DEFAULT NULL,
    dateService DATE NOT NULL,
    type VARCHAR(50) DEFAULT NULL,
    PRIMARY KEY (Id_Service)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Subir (
    Id_Voiture INT NOT NULL,
    Id_Service INT NOT NULL,
    PRIMARY KEY (Id_Voiture, Id_Service),
    FOREIGN KEY (Id_Voiture) REFERENCES Voiture(Id_Voiture),
    FOREIGN KEY (Id_Service) REFERENCES Service(Id_Service)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE D_essai (
    Id_D_essai INT AUTO_INCREMENT,
    dateSouhaite DATE NOT NULL,
    heureSouhaite TIME NOT NULL,
    lieuDEssai VARCHAR(50) NOT NULL,
    commentaires TEXT DEFAULT NULL,
    statut VARCHAR(20) NOT NULL DEFAULT 'En attente',
    Id_Login INT NOT NULL,
    Id_Voiture INT NOT NULL,
    PRIMARY KEY (Id_D_essai),
    FOREIGN KEY (Id_Login) REFERENCES Login(Id_Login),
    FOREIGN KEY (Id_Voiture) REFERENCES Voiture(Id_Voiture)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Contact (
    Id_Contact INT AUTO_INCREMENT,
    message TEXT DEFAULT NULL,
    dateMessage DATE DEFAULT NULL,
    statut VARCHAR(50) DEFAULT NULL,
    reponse VARCHAR(250) DEFAULT NULL,
    Id_Client INT NOT NULL,
    PRIMARY KEY (Id_Contact),
    FOREIGN KEY (Id_Client) REFERENCES Client(Id_Client)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE Contact_Reponse (
    Id_Reponse INT AUTO_INCREMENT,
    reponse TEXT NOT NULL,
    dateReponse DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    Id_Contact INT NOT NULL,
    PRIMARY KEY (Id_Reponse),
    FOREIGN KEY (Id_Contact) REFERENCES Contact(Id_Contact) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE idees (
    id_idee INT AUTO_INCREMENT,
    message TEXT NOT NULL,
    dateEnvoi DATETIME DEFAULT CURRENT_TIMESTAMP,
    Id_Login INT NOT NULL,
    PRIMARY KEY (id_idee),
    FOREIGN KEY (Id_Login) REFERENCES Login(Id_Login) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE hero_sections (
    id INT AUTO_INCREMENT,
    page_name VARCHAR(50) NOT NULL,
    titre VARCHAR(255) NOT NULL,
    sous_titre TEXT NOT NULL,
    image_path VARCHAR(255) DEFAULT 'assets/img/default-hero.jpg',
    updated_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE KEY uk_hero_page (page_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE contenu_site (
    id INT AUTO_INCREMENT,
    cle VARCHAR(100) NOT NULL,
    titre TEXT NOT NULL,
    description TEXT NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_contenu_cle (cle)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE adresse (
    id_adresse INT AUTO_INCREMENT,
    titre VARCHAR(100) NOT NULL,
    lieu VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    PRIMARY KEY (id_adresse)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE ouverture (
    id_ouverture INT AUTO_INCREMENT,
    titre VARCHAR(100) NOT NULL,
    jour VARCHAR(20) NOT NULL,
    heure_debut VARCHAR(10) NOT NULL,
    heure_fin VARCHAR(10) NOT NULL,
    PRIMARY KEY (id_ouverture)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE equipe (
    id_equipe INT AUTO_INCREMENT,
    titre VARCHAR(100) NOT NULL,
    nom VARCHAR(100) NOT NULL,
    numero VARCHAR(20) NOT NULL,
    email VARCHAR(100) NOT NULL,
    PRIMARY KEY (id_equipe)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- TRIGGERS 
DELIMITER $$

CREATE TRIGGER trg_contact_before_insert
BEFORE INSERT ON Contact FOR EACH ROW
BEGIN
    IF NEW.dateMessage IS NULL THEN
        SET NEW.dateMessage = CURDATE();
    END IF;
    IF NEW.statut IS NULL OR NEW.statut = '' THEN
        SET NEW.statut = 'non_lu';
    END IF;
END$$

CREATE TRIGGER trg_essai_before_insert
BEFORE INSERT ON D_essai FOR EACH ROW
BEGIN
    IF NEW.dateSouhaite < CURDATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'La date de l''essai ne peut pas etre anterieure a aujourd''hui.';
    END IF;
    IF NEW.lieuDEssai IS NULL OR TRIM(NEW.lieuDEssai) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Le lieu de l''essai est obligatoire.';
    END IF;
END$$

-- PROCÉDURES STOCKÉES 

CREATE PROCEDURE sp_marquer_lu(IN p_id_contact INT)
BEGIN
    UPDATE Contact
       SET statut = 'lu'
     WHERE Id_Contact = p_id_contact
       AND (statut IS NULL OR statut = 'non_lu');
END$$

CREATE PROCEDURE sp_repondre_contact(IN p_id_contact INT, IN p_reponse TEXT)
BEGIN
    DECLARE v_exists INT DEFAULT 0;
    SELECT COUNT(*) INTO v_exists FROM Contact WHERE Id_Contact = p_id_contact;
    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Message de contact introuvable.';
    END IF;
    START TRANSACTION;
        INSERT INTO Contact_Reponse (Id_Contact, reponse, dateReponse)
        VALUES (p_id_contact, p_reponse, NOW());
        UPDATE Contact
           SET statut  = 'repondus',
               reponse = p_reponse
         WHERE Id_Contact = p_id_contact;
    COMMIT;
END$$

CREATE PROCEDURE sp_stats_contact()
BEGIN
    SELECT
        COUNT(*) AS total,
        COALESCE(SUM(CASE WHEN statut IS NULL OR statut NOT IN ('lu', 'repondus') THEN 1 ELSE 0 END), 0) AS non_lus,
        COALESCE(SUM(CASE WHEN statut = 'lu' THEN 1 ELSE 0 END), 0) AS lus,
        COALESCE(SUM(CASE WHEN statut = 'repondus' THEN 1 ELSE 0 END), 0) AS repondus
    FROM Contact;
END$$

DELIMITER ;
